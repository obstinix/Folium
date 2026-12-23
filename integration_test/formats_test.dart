// Imports, reads and converts one document of every format on a real device or
// simulator, with the engine built for that platform.
//
//   flutter test integration_test --dart-define=RUBRIUM_SAMPLES=<folder>
//
// The folder is one the app can read there: a path on the Mac for the iOS
// simulator, /data/local/tmp/... for Android.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rubrium/app.dart';
import 'package:rubrium/convert/conversion_service.dart';
import 'package:rubrium/core/state.dart';
import 'package:rubrium/files/importer.dart';
import 'package:rubrium/library/library_repository.dart';
import 'package:rubrium/reader/reader_controller.dart';
import 'package:rubrium/reader/reading_style.dart';
import 'package:rubrium/storage/database.dart';
import 'package:rubrium/storage/library_files.dart';
import 'package:rubrium_engine/rubrium_engine.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

const _samples = String.fromEnvironment('RUBRIUM_SAMPLES');

/// Each file with words that must be on one of its first pages.
const _documents = {
  'sample.fb2': 'the quick brown fox',
  'sample.rtf': 'Plain, bold, italic',
  'sample.xps': 'Rubrium XPS sample page 1',
  'sample.oxps': 'Rubrium XPS sample page 1',
  'sample.ps': 'Rubrium PostScript sample',
  'sample.cbz': '',
  'sample.cbr': '',
  'sample.pdf': '',
  'sample.mobi': '',
  'sample.azw3': '',
  'sample.djvu': '',
  // Last, so that it is the book being read when the app itself starts.
  'sample.epub': 'Chapter 1, paragraph 1',
};

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('every format imports, opens and converts', (tester) async {
    final temp = Directory('${(await getTemporaryDirectory()).path}/device_test');
    if (temp.existsSync()) temp.deleteSync(recursive: true);
    final files = LibraryFiles(root: Directory('${temp.path}/root'), scratch: Directory('${temp.path}/scratch'));
    await files.prepare();
    await installFonts(files);
    final db = AppDatabase(NativeDatabase(files.database));
    final container = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db), libraryFilesProvider.overrideWithValue(files)]);

    final books = <Book>[];
    for (final MapEntry(key: name, value: words) in _documents.entries) {
      final result = await container.read(importerProvider).import(File('$_samples/$name'));
      expect(result, isA<Imported>(), reason: '$name: ${result is ImportFailed ? result.failure : ''}');
      final book = (result as Imported).book;
      books.add(book);

      final library = container.read(libraryProvider);
      final reader = ReaderController(book: book, library: library, path: library.readable(book).path, fontDirectory: files.fonts.path);
      await reader.open();
      const size = Size(390, 844);
      const style = ReadingStyle();
      await reader.configure(style, size, style.layoutFor(size, top: 60, bottom: 60, sides: 0), 2);
      final text = StringBuffer();
      for (var i = 0; i < 4 && words.isNotEmpty && !text.toString().contains(words); i++) {
        final page = (await reader.info(reader.current))!.text;
        text.write(page.substring(0, page.length).replaceAll('\n', ' '));
        await reader.goTo((chapter: reader.current.chapter, page: i + 1));
      }
      expect(text.toString(), contains(words), reason: name);
      await reader.close();
    }

    final queue = container.read(conversionQueueProvider.notifier);
    await queue.enqueue(books, const ConversionOptions());
    for (final row in await db.select(db.conversions).get()) {
      expect((row.status, row.error), (ConversionStatus.done, null), reason: row.title);
      final pdf = EngineDocument.open(queue.output(row)!.path, 'pdf');
      expect(pdf.pageCount(0), row.pages, reason: row.title);
      pdf.close();
    }

    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const RubriumApp()));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Rubrium Sampler'), findsWidgets);
    await tester.tap(find.text('Rubrium Sampler').first);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // Long enough for a picture of the open book to be taken from outside.
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: int.fromEnvironment('HOLD'))));
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await db.close();
    temp.deleteSync(recursive: true);
  }, timeout: const Timeout(Duration(minutes: 5)));
}
