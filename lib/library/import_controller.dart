import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/failure.dart';
import '../core/state.dart';
import '../files/importer.dart';
import '../files/platform.dart';

class ImportProgress {
  const ImportProgress(this.done, this.total, this.name);
  final int done, total;
  final String name;
}

/// Runs imports one at a time and reports progress while they last.
class ImportController extends Notifier<ImportProgress?> {
  Future<void> _tail = Future.value();
  final _results = StreamController<List<ImportResult>>.broadcast();

  /// One event per finished batch.
  Stream<List<ImportResult>> get results => _results.stream;

  @override
  ImportProgress? build() {
    final subscription = ref.read(platformFilesProvider).opened.listen(add);
    ref.onDispose(() {
      subscription.cancel();
      _results.close();
    });
    return null;
  }

  Future<void> takeLaunchFiles() async {
    try {
      final files = await ref.read(platformFilesProvider).takeLaunchFiles();
      if (files.isNotEmpty) await add(files);
    } on MissingPluginException {
      // No native side in tests.
    }
  }

  Future<void> pick() async {
    final files = await ref.read(platformFilesProvider).pick();
    if (files.isNotEmpty) await add(files);
  }

  Future<List<ImportResult>> add(List<PickedFile> files) {
    final batch = Completer<List<ImportResult>>();
    _tail = _tail.then((_) async {
      final results = <ImportResult>[];
      for (final picked in files) {
        state = ImportProgress(results.length, files.length, picked.name);
        results.add(picked.file.path.isEmpty ? ImportFailed(picked.name, const Failure('The app that owns this file would not share it.')) : await ref.read(importerProvider).import(picked.file, name: picked.name, consume: true));
      }
      state = null;
      batch.complete(results);
      if (!_results.isClosed) _results.add(results);
    });
    return batch.future;
  }
}

final importControllerProvider = NotifierProvider<ImportController, ImportProgress?>(ImportController.new);
