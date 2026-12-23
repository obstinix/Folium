import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../core/failure.dart';
import '../core/state.dart';
import '../files/importer.dart';
import '../files/platform.dart';

class ImportProgress {
  const ImportProgress(this.done, this.total, this.name);
  final int done, total;
  final String name;
}

/// A finished batch. [sent] files came from another app rather than the picker.
class ImportBatch {
  const ImportBatch(this.results, {required this.sent});
  final List<ImportResult> results;
  final bool sent;
}

/// Runs imports one at a time and reports progress while they last.
class ImportController extends Notifier<ImportProgress?> {
  Future<void> _tail = Future.value();
  final _results = StreamController<ImportBatch>.broadcast();

  /// One event per finished batch.
  Stream<ImportBatch> get results => _results.stream;

  @override
  ImportProgress? build() {
    final subscription = ref.read(platformFilesProvider).opened.listen((files) => add(files, sent: true));
    ref.onDispose(() {
      subscription.cancel();
      _results.close();
    });
    return null;
  }

  Future<void> takeLaunchFiles() async {
    try {
      final files = await ref.read(platformFilesProvider).takeLaunchFiles();
      if (files.isNotEmpty) await add(files, sent: true);
    } on MissingPluginException {
      // No native side in tests.
    }
  }

  /// Brings back books whose record was lost with a damaged database.
  Future<void> takeReturningBooks() async {
    final folder = ref.read(libraryFilesProvider).returning;
    if (!folder.existsSync()) return;
    await add([
      await for (final file in folder.list())
        if (file is File) PickedFile(file, 'Recovered book${p.extension(file.path)}'),
    ]);
    if (await folder.list().isEmpty) await folder.delete();
  }

  Future<void> pick() async {
    final files = await ref.read(platformFilesProvider).pick();
    if (files.isNotEmpty) await add(files);
  }

  Future<List<ImportResult>> add(List<PickedFile> files, {bool sent = false}) {
    final batch = Completer<List<ImportResult>>();
    _tail = _tail.then((_) async {
      final results = <ImportResult>[];
      for (final picked in files) {
        state = ImportProgress(results.length, files.length, picked.name);
        results.add(
          picked.file.path.isEmpty
              ? ImportFailed(
                  picked.name,
                  Failure(
                    picked.deviceFull ? 'There is too little free storage on this device for this file.' : 'The app that owns this file would not share it.',
                  ),
                )
              : await ref.read(importerProvider).import(picked.file, name: picked.name, consume: true),
        );
      }
      state = null;
      batch.complete(results);
      if (!_results.isClosed) _results.add(ImportBatch(results, sent: sent));
    });
    return batch.future;
  }
}

final importControllerProvider = NotifierProvider<ImportController, ImportProgress?>(ImportController.new);
