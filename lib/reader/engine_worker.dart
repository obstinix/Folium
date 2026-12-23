import 'dart:async';
import 'dart:collection';
import 'dart:isolate';

import 'package:rubrium_engine/rubrium_engine.dart';

/// Lower runs first.
enum WorkPriority { visible, nearby, background }

class WorkCancelled implements Exception {
  const WorkCancelled();
}

typedef EngineTask<R> = R Function(EngineDocument document);

/// Owns one open document on its own isolate, so that decoding and layout
/// never hold up a frame. Tasks run one at a time, most urgent first.
class EngineWorker {
  EngineWorker._(this._commands, this._isolate, this._replies);

  static Future<EngineWorker> open(String path, String kind, {String? password, String? fontDirectory}) async {
    final replies = ReceivePort();
    final ready = Completer<Object?>();
    late final EngineWorker worker;
    var opened = false;
    replies.listen((message) {
      if (!opened) {
        opened = true;
        ready.complete(message);
      } else {
        worker._onReply(message);
      }
    });
    final Isolate isolate;
    try {
      isolate = await Isolate.spawn(_main, (replies.sendPort, path, kind, password, fontDirectory), onExit: replies.sendPort, debugName: 'rubrium-engine');
    } catch (_) {
      replies.close();
      rethrow;
    }
    final first = await ready.future;
    if (first is! SendPort) {
      replies.close();
      throw first is EngineException ? first : const EngineException(EngineFailure.generic);
    }
    worker = EngineWorker._(first, isolate, replies);
    return worker;
  }

  final SendPort _commands;
  final Isolate _isolate;
  final ReceivePort _replies;
  final _queues = [for (final _ in WorkPriority.values) Queue<_Job>()];
  _Job? _running;
  bool _closed = false;
  final _done = Completer<void>();

  /// Runs [task] on the document's isolate. If [isStale] is true by the time
  /// its turn comes, the task is dropped with [WorkCancelled].
  Future<R> run<R>(EngineTask<R> task, {WorkPriority priority = WorkPriority.visible, bool Function()? isStale}) {
    if (_closed) return Future.error(const WorkCancelled());
    final job = _Job(task, isStale);
    _queues[priority.index].add(job);
    _pump();
    return job.completer.future.then((value) => value as R);
  }

  void _pump() {
    if (_running != null || _closed) return;
    for (final queue in _queues) {
      while (queue.isNotEmpty) {
        final job = queue.removeFirst();
        if (job.isStale?.call() ?? false) {
          job.completer.completeError(const WorkCancelled());
          continue;
        }
        _running = job;
        _commands.send(job.task);
        return;
      }
    }
  }

  void _onReply(Object? message) {
    final job = _running;
    _running = null;
    if (message == null) {
      // The isolate ended.
      if (job != null) job.completer.completeError(const EngineException(EngineFailure.generic, 'engine stopped'));
      _failPending();
      _replies.close();
      if (!_done.isCompleted) _done.complete();
      return;
    }
    if (job != null) {
      switch (message) {
        case (true, final Object? value):
          job.completer.complete(value);
        case (false, final Object error):
          job.completer.completeError(error);
      }
    }
    if (_closed) {
      _commands.send(null);
    } else {
      _pump();
    }
  }

  void _failPending() {
    for (final queue in _queues) {
      for (final job in queue) {
        job.completer.completeError(const WorkCancelled());
      }
      queue.clear();
    }
  }

  /// Finishes the current task, then frees the document.
  Future<void> close() {
    if (!_closed) {
      _closed = true;
      _failPending();
      if (_running == null) _commands.send(null);
    }
    return _done.future.timeout(const Duration(seconds: 10), onTimeout: () => _isolate.kill());
  }

  static void _main((SendPort, String, String, String?, String?) args) {
    final (replies, path, kind, password, fonts) = args;
    final EngineDocument document;
    try {
      if (fonts != null) setEngineFontDirectory(fonts);
      document = EngineDocument.open(path, kind);
      if (document.needsPassword && !(password != null && document.authenticate(password))) {
        document.close();
        throw const EngineException(EngineFailure.password);
      }
    } on EngineException catch (error) {
      Isolate.exit(replies, error);
    }
    final commands = ReceivePort();
    replies.send(commands.sendPort);
    commands.listen((message) {
      if (message == null) {
        document.close();
        commands.close();
        return;
      }
      try {
        replies.send((true, (message as Function)(document)));
      } on EngineException catch (error) {
        replies.send((false, error));
      } catch (error) {
        replies.send((false, EngineException(EngineFailure.generic, '$error')));
      }
    });
  }
}

class _Job {
  _Job(this.task, this.isStale);
  final Function task;
  final bool Function()? isStale;
  final completer = Completer<Object?>();
}
