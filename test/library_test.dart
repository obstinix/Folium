import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rubrium/library/library_repository.dart';
import 'package:rubrium/library/notes.dart';
import 'package:rubrium/metadata/book_metadata.dart';
import 'package:rubrium/storage/database.dart';

import 'support/harness.dart';

void main() {
  group('arranging', () {
    final books = [
      fakeBook('Emma', author: 'Jane Austen', added: DateTime(2026, 1, 1), opened: DateTime(2026, 5, 1), progress: 0.4),
      fakeBook('Dracula', author: 'Bram Stoker', added: DateTime(2026, 1, 3), favourite: true),
      fakeBook('Beowulf', added: DateTime(2026, 1, 2), format: 'pdf'),
      fakeBook('Ulysses', author: 'James Joyce', added: DateTime(2026, 1, 4), opened: DateTime(2026, 6, 1), finished: DateTime(2026, 7, 1), progress: 1),
    ];
    List<String> titles(LibraryView view, [List<ShelfEntry> entries = const []]) => [for (final b in arrange(books, view, entries)) b.title];

    test('sorts', () {
      expect(titles(const LibraryView(sort: LibrarySort.title)), ['Beowulf', 'Dracula', 'Emma', 'Ulysses']);
      expect(titles(const LibraryView(sort: LibrarySort.added)), ['Ulysses', 'Dracula', 'Beowulf', 'Emma']);
      expect(titles(const LibraryView(sort: LibrarySort.opened)), ['Ulysses', 'Emma', 'Dracula', 'Beowulf']);
      expect(titles(const LibraryView(sort: LibrarySort.author)), ['Emma', 'Ulysses', 'Dracula', 'Beowulf'], reason: 'Austen, Joyce, Stoker, then no author');
      expect(titles(const LibraryView(sort: LibrarySort.progress)).take(2), ['Ulysses', 'Emma']);
    });

    test('filters by group, format and shelf', () {
      LibraryView group(BuiltInGroup g) => LibraryView(sort: LibrarySort.title, group: BuiltIn(g));
      expect(titles(group(BuiltInGroup.reading)), ['Emma']);
      expect(titles(group(BuiltInGroup.unread)), ['Beowulf', 'Dracula']);
      expect(titles(group(BuiltInGroup.finished)), ['Ulysses']);
      expect(titles(group(BuiltInGroup.favourites)), ['Dracula']);
      expect(titles(const LibraryView(formats: {'pdf'})), ['Beowulf']);
      expect(
        titles(const LibraryView(sort: LibrarySort.title, group: OnShelf(7)), const [
          ShelfEntry(shelf: 7, book: 'Emma'),
          ShelfEntry(shelf: 8, book: 'Dracula'),
        ]),
        ['Emma'],
      );
    });

    test('searches every word, ignoring accents and case', () {
      final shelf = [...books, fakeBook('Jane Eyre', author: 'Charlotte Brontë')];
      expect(searchBooks(shelf, 'bronte').single.title, 'Jane Eyre');
      expect(searchBooks(shelf, 'JANE emma').single.title, 'Emma');
      expect(searchBooks(shelf, 'jane joyce'), isEmpty);
      expect(searchBooks(shelf, '  '), isEmpty);
    });

    test('folds every accented letter it lists', () {
      expect(foldText('ÀÇÉÑÖŠŽ łødź ığİ'), startsWith('aceno'));
      expect(foldText('Žižek Łódź Dvořák'), 'zizek lodz dvorak');
    });
  });

  group('storing', () {
    late TestLibrary library;
    late LibraryRepository repo;
    setUp(() async {
      library = TestLibrary();
      await library.open();
      repo = library.container.read(libraryProvider);
    });
    tearDown(() => library.destroy());

    Future<void> restart() async {
      await library.restart();
      repo = library.container.read(libraryProvider);
    }

    test('position, metadata, shelves, marks and sessions survive a restart', () async {
      final book = await library.bring('sample.fb2');
      await repo.savePosition(book.id, section: 3, offset: 120, progress: 0.5);
      await repo.updateMetadata(book.id, title: 'The Sample', author: ' Someone ', isbn: '');
      await repo.setFavourite([book.id], true);
      final shelf = (await repo.createShelf('Holiday'))!;
      await repo.setOnShelf(shelf.id, [book.id], true);
      await repo.addMark(book: book.id, color: 'sky', section: 3, start: 10, end: 20, quote: 'words', note: 'mine', chapterTitle: 'Three');
      await repo.addSession(book.id, DateTime(2026, 3, 4, 20), 600, 12);
      await restart();

      final after = (await repo.book(book.id))!;
      expect((after.section, after.offset, after.progress), (3, 120, 0.5));
      expect((after.title, after.author, after.isbn, after.sortTitle, after.favourite), ('The Sample', 'Someone', null, 'sample', true));
      expect((await repo.watchShelfEntries().first).single.book, book.id);
      final mark = (await repo.watchMarks(book.id).first).single;
      expect((mark.color, mark.start, mark.end, mark.quote, mark.note, mark.chapterTitle), ('sky', 10, 20, 'words', 'mine', 'Three'));
      expect((await repo.watchSessions().first).single.seconds, 600);
    });

    test('reaching the end finishes a book, and starting over resets it', () async {
      final book = await library.bring('sample.fb2');
      await repo.savePosition(book.id, section: 1, offset: 5, progress: 1);
      final finished = (await repo.book(book.id))!.finishedAt;
      expect(finished, isNotNull);
      await repo.savePosition(book.id, section: 0, offset: 0, progress: 0.1);
      expect((await repo.book(book.id))!.finishedAt, finished, reason: 'leafing back does not unfinish it');
      await repo.setFinished(book.id, false);
      final reset = (await repo.book(book.id))!;
      expect((reset.finishedAt, reset.progress, reset.section), (null, 0.0, 0));
    });

    test('removing a book removes its files, notes and shelf entries', () async {
      final book = await library.bring('sample.fb2');
      final shelf = (await repo.createShelf('A'))!;
      await repo.setOnShelf(shelf.id, [book.id], true);
      await repo.addMark(book: book.id, section: 0, start: 0, end: 0, quote: 'x');
      expect(repo.original(book).existsSync(), isTrue);
      await repo.remove([book.id]);
      expect(library.files.bookFolder(book.id).existsSync(), isFalse);
      expect(await repo.watchAllMarks().first, isEmpty);
      expect(await repo.watchShelfEntries().first, isEmpty);
      expect(await repo.watchShelves().first, hasLength(1));
      expect(File('$samples/sample.fb2').existsSync(), isTrue, reason: 'the source file is not ours to delete');
    });

    test('shelf names are unique', () async {
      final a = (await repo.createShelf('Poems'))!;
      expect(await repo.createShelf('Poems '), isNull);
      final b = (await repo.createShelf('Plays'))!;
      expect(await repo.renameShelf(b.id, 'Poems'), isFalse);
      expect(await repo.renameShelf(a.id, 'Poems'), isTrue);
      await repo.deleteShelf(a.id);
      expect((await repo.watchShelves().first).single.name, 'Plays');
    });

    test('an import cut short leaves nothing behind after the next start', () async {
      final book = await library.bring('sample.fb2');
      final stray = library.files.bookFolder('0123')..createSync(recursive: true);
      File('${stray.path}/original.epub').writeAsStringSync('half');
      await library.files.removeLeftovers(library.db);
      expect(stray.existsSync(), isFalse);
      expect(repo.original(book).existsSync(), isTrue);
    });

    test('page counts are kept for one layout per book', () async {
      final book = await library.bring('sample.fb2');
      await repo.savePageCounts(book.id, 'a', [3, 4]);
      expect(await repo.pageCounts(book.id, 'a'), [3, 4]);
      await repo.savePageCounts(book.id, 'b', [5]);
      expect(await repo.pageCounts(book.id, 'a'), isNull);
      expect(await repo.pageCounts(book.id, 'b'), [5]);
    });
  });

  test('notes export as Markdown', () {
    Mark mark(String quote, {String? color, String note = '', String? chapter}) =>
        Mark(id: 1, book: 'b', color: color, section: 0, start: 0, end: 1, quote: quote, note: note, chapterTitle: chapter, createdAt: DateTime(2026));
    final text = notesAsMarkdown({
      fakeBook('Emma', author: 'Jane Austen'): [
        mark('First\nline', color: 'straw', note: 'Good', chapter: 'One'),
        mark('A page', chapter: 'One'),
        mark('Next', color: 'sky', chapter: 'Two'),
      ],
    });
    expect(text, '# Emma\nJane Austen\n\n## One\n\n> First\n> line\n\nGood\n\nBookmark: A page\n\n## Two\n\n> Next\n\n');
  });

  test(
    'sort keys ignore articles',
    () => expect(
      [sortKey('The Hobbit'), sortKey('Theory'), surnameKey('Lewis Carroll'), surnameKey('Carroll, Lewis')],
      ['hobbit', 'theory', 'carroll lewis', 'carroll, lewis'],
    ),
  );

  test('every licence shown in the app is bundled', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final name in ['agpl-3.0', 'mupdf', 'djvulibre', 'libmobi', 'libarchive', 'mupdf-thirdparty']) {
      expect((await rootBundle.loadString('assets/licences/$name.txt')).length, greaterThan(200), reason: name);
    }
    for (final name in ['Atkinson', 'Literata', 'Vollkorn', 'OpenDyslexic']) {
      expect(await rootBundle.loadString('assets/fonts/licences/OFL-$name.txt'), contains('SIL OPEN FONT LICENSE'), reason: name);
    }
  });
}
