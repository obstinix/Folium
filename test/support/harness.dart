import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rubrium/core/state.dart';
import 'package:rubrium/files/importer.dart';
import 'package:rubrium/files/platform.dart';
import 'package:rubrium/storage/database.dart';
import 'package:rubrium/storage/library_files.dart';

/// Real documents used by the tests; see CONTRIBUTING.md for how to get them.
final samples = Platform.environment['RUBRIUM_SAMPLES'] ?? 'test/samples';

/// A library in a temporary folder with a real database on disk.
class TestLibrary {
  TestLibrary() : temp = Directory.systemTemp.createTempSync('rubrium_test') {
    files = LibraryFiles(root: Directory('${temp.path}/root'), scratch: Directory('${temp.path}/scratch'));
  }

  final Directory temp;
  late final LibraryFiles files;
  late AppDatabase db;
  late ProviderContainer container;
  FakePlatformFiles platform = FakePlatformFiles();

  Future<void> open() async {
    await files.prepare();
    await files.fonts.create(recursive: true);
    for (final font in Directory('assets/fonts').listSync().whereType<File>()) {
      final target = File('${files.fonts.path}/${font.uri.pathSegments.last}');
      if (!target.existsSync()) font.copySync(target.path);
    }
    db = AppDatabase(NativeDatabase(files.database));
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      libraryFilesProvider.overrideWithValue(files),
      platformFilesProvider.overrideWithValue(platform),
      initialPreferencesProvider.overrideWithValue(await PreferenceStore.readAll(db)),
    ]);
  }

  /// Closes and opens everything again, as if the app had been restarted.
  Future<void> restart() async {
    await close();
    await open();
  }

  Future<void> close() async {
    container.dispose();
    await db.close();
  }

  Future<void> destroy() async {
    await close();
    temp.deleteSync(recursive: true);
  }

  Future<Book> bring(String name) async {
    final result = await container.read(importerProvider).import(File('$samples/$name'));
    if (result is! Imported) fail('$name was not imported: ${result is ImportFailed ? result.failure : result}');
    return result.book;
  }
}

class FakePlatformFiles implements PlatformFiles {
  final saved = <String, int>{};
  bool folderFails = false;

  @override
  Stream<List<PickedFile>> get opened => const Stream.empty();
  @override
  Future<List<PickedFile>> takeLaunchFiles() async => const [];
  @override
  Future<List<PickedFile>> pick() async => const [];
  @override
  Future<bool> saveAs(File file, String name) async => true;
  @override
  Future<OutputFolder?> pickFolder() async => null;
  @override
  Future<bool> define(String text) async => false;
  @override
  Future<void> saveToFolder(File file, String name, OutputFolder folder) async {
    if (folderFails) throw const FileSystemException('No space');
    saved[name] = await file.length();
  }
}

/// A hand-made book row for tests that need no file.
Book fakeBook(String title, {String? author, String format = 'epub', DateTime? added, DateTime? opened, DateTime? finished, bool favourite = false, double progress = 0}) => Book(
      id: title,
      title: title,
      sortTitle: title.toLowerCase(),
      author: author,
      format: format,
      fileName: '$title.$format',
      filePath: 'books/$title/original.$format',
      coverAspect: 0.68,
      sizeBytes: 1000,
      checksum: title,
      reflowable: true,
      favourite: favourite,
      addedAt: added ?? DateTime(2026),
      openedAt: opened,
      finishedAt: finished,
      progress: progress,
      section: 0,
      offset: 0,
      pictures: fromStart,
    );
