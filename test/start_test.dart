import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rubrium/core/state.dart';
import 'package:rubrium/files/importer.dart';
import 'package:rubrium/files/platform.dart';
import 'package:rubrium/library/import_controller.dart';
import 'package:rubrium/library/library_repository.dart';
import 'package:rubrium/start.dart';
import 'package:rubrium/storage/database.dart';

import 'support/harness.dart';

void main() {
  late TestLibrary library;
  late Book book;

  setUp(() async {
    library = TestLibrary();
    await library.open();
    book = await library.bring('sample.fb2');
    final repo = library.container.read(libraryProvider);
    await repo.createShelf('Poems');
    await library.db
        .into(library.db.marks)
        .insert(MarksCompanion.insert(book: book.id, section: 0, start: 3, end: 9, quote: 'quote', createdAt: DateTime(2026)));
    await library.db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    await library.close();
  });
  tearDown(() => library.temp.deleteSync(recursive: true));

  /// Starts the app's library, lets lost books return, and looks at the result.
  Future<({List<Book> books, int marks, int shelves, bool repaired})> start() async {
    final ProviderContainer container = await openLibrary(library.files);
    final db = container.read(databaseProvider);
    await container.read(importControllerProvider.notifier).takeReturningBooks();
    final result = (
      books: await db.select(db.books).get(),
      marks: (await db.select(db.marks).get()).length,
      shelves: (await db.select(db.shelves).get()).length,
      repaired: container.read(libraryRepairedProvider),
    );
    container.dispose();
    await db.close();
    return result;
  }

  void expectReadable(Book book) => expect(library.files.resolve(book.filePath).existsSync(), isTrue);

  test('a healthy library opens as it was', () async {
    final now = await start();
    expect(now.books.single.id, book.id);
    expect((now.marks, now.shelves, now.repaired), (1, 1, false));
  });

  test('books return when the database is unreadable or gone', () async {
    library.files.database.writeAsBytesSync(List.filled(20000, 0x5A));
    var now = await start();
    expect(now.repaired, isTrue);
    expect(now.books.single.title, book.title);
    expectReadable(now.books.single);

    library.files.database.deleteSync();
    now = await start();
    expect(now.books.single.title, book.title);
    expectReadable(now.books.single);

    now = await start();
    expect(now.repaired, isFalse, reason: 'the repair happens once');
    expect(now.books, hasLength(1));
    expect(library.files.damaged.existsSync(), isFalse);
    expect(library.files.returning.existsSync(), isFalse);
  });

  test('no single damaged page loses a book or keeps the app from opening', () async {
    final healthy = library.files.database.readAsBytesSync();
    final pageSize = healthy[16] << 8 | healthy[17];
    var kept = 0;
    final pages = healthy.length ~/ pageSize;
    for (var page = 1; page < pages; page++) {
      library.files.database.writeAsBytesSync([...healthy]..fillRange(page * pageSize, (page + 1) * pageSize, 0xA5));
      final now = await start();
      expect(now.books, hasLength(1), reason: 'page $page');
      expectReadable(now.books.single);
      if (now.marks == 1 && now.shelves == 1) kept++;
      // The next round starts from the same library, with the same file.
      final original = library.files.resolve(now.books.single.filePath);
      if (now.books.single.id != book.id) {
        library.files.bookFolder(book.id).createSync(recursive: true);
        original.renameSync(library.files.resolve(book.filePath).path);
      }
    }
    expect(kept, greaterThan(pages ~/ 2), reason: 'notes and shelves survive most damage');
  });

  test('a rejected file from another app does not stay in the cache', () async {
    await library.open();
    final sent = File('${library.temp.path}/sent')..writeAsStringSync('not a book');
    expect(await library.container.read(importerProvider).import(sent, name: 'a.xyz', consume: true), isA<ImportFailed>());
    expect(sent.existsSync(), isFalse);
    await library.close();
  });

  test('a file that could not be fetched says why', () async {
    await library.open();
    final imports = library.container.read(importControllerProvider.notifier);
    final results = await imports.add([PickedFile(File(''), 'a.epub'), PickedFile(File(''), 'b.epub', deviceFull: true)]);
    expect([for (final r in results) (r as ImportFailed).failure.message], [contains('would not share'), contains('storage')]);
    await library.close();
  });

  testWidgets('if the library cannot be opened, the app says so and tries again', (tester) async {
    var tries = 0;
    await tester.pumpWidget(StartFailure(onRetry: () => tries++));
    expect(find.text('Your library could not be opened'), findsOne);
    await tester.tap(find.text('Try again'));
    expect(tries, 1);
  });
}
