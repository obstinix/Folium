import 'dart:io';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/state.dart';
import '../metadata/book_metadata.dart';
import '../storage/database.dart';
import '../storage/library_files.dart';

/// Reads and changes everything the library remembers about books.
class LibraryRepository {
  LibraryRepository(this._db, this._files);
  final AppDatabase _db;
  final LibraryFiles _files;

  File? cover(Book book) => book.coverPath == null ? null : _files.resolve(book.coverPath!);
  File original(Book book) => _files.resolve(book.filePath);
  File readable(Book book) => _files.resolve(book.readingPath ?? book.filePath);

  Stream<List<Book>> watchBooks() => _db.select(_db.books).watch();
  Stream<Book?> watchBook(String id) => (_db.select(_db.books)..where((b) => b.id.equals(id))).watchSingleOrNull();
  Future<Book?> book(String id) => (_db.select(_db.books)..where((b) => b.id.equals(id))).getSingleOrNull();

  Future<void> _edit(String id, BooksCompanion change) => (_db.update(_db.books)..where((b) => b.id.equals(id))).write(change);

  Future<void> setFavourite(Iterable<String> ids, bool value) =>
      (_db.update(_db.books)..where((b) => b.id.isIn(ids))).write(BooksCompanion(favourite: Value(value)));

  Future<void> markOpened(String id) => _edit(id, BooksCompanion(openedAt: Value(DateTime.now())));

  Future<void> savePosition(String id, {required int section, required int offset, int pictures = 0, required double progress}) => _db.transaction(() async {
    final current = await book(id);
    if (current == null) return;
    await _edit(
      id,
      BooksCompanion(
        section: Value(section),
        offset: Value(offset),
        pictures: Value(pictures),
        progress: Value(progress),
        finishedAt: progress >= 1 && current.finishedAt == null ? Value(DateTime.now()) : const Value.absent(),
      ),
    );
  });

  Future<void> setFinished(String id, bool finished) => _edit(
    id,
    finished
        ? BooksCompanion(finishedAt: Value(DateTime.now()), progress: const Value(1))
        : const BooksCompanion(finishedAt: Value(null), progress: Value(0), section: Value(0), offset: Value(0), pictures: Value(fromStart)),
  );

  Future<void> setPageCount(String id, int pages) => _edit(id, BooksCompanion(pageCount: Value(pages)));

  Future<void> updateMetadata(
    String id, {
    required String title,
    String? author,
    String? publisher,
    String? published,
    String? language,
    String? isbn,
    String? description,
  }) {
    String? clean(String? v) => v == null || v.trim().isEmpty ? null : v.trim();
    final name = clean(title) ?? 'Untitled';
    return _edit(
      id,
      BooksCompanion(
        title: Value(name),
        sortTitle: Value(sortKey(name)),
        author: Value(clean(author)),
        publisher: Value(clean(publisher)),
        published: Value(clean(published)),
        language: Value(clean(language)),
        isbn: Value(clean(isbn)),
        description: Value(clean(description)),
      ),
    );
  }

  /// Removes books with their notes and files. Other apps' copies are untouched.
  Future<void> remove(Iterable<String> ids) async {
    await (_db.delete(_db.books)..where((b) => b.id.isIn(ids))).go();
    for (final id in ids) {
      final folder = _files.bookFolder(id);
      if (await folder.exists()) await folder.delete(recursive: true);
    }
  }

  // Shelves ------------------------------------------------------------------

  Stream<List<Shelf>> watchShelves() => (_db.select(_db.shelves)..orderBy([(s) => OrderingTerm(expression: s.name.lower())])).watch();
  Stream<List<ShelfEntry>> watchShelfEntries() => _db.select(_db.shelfEntries).watch();

  /// Returns null if a shelf with that name exists already.
  Future<Shelf?> createShelf(String name) => _db
      .into(_db.shelves)
      .insertReturningOrNull(
        ShelvesCompanion.insert(name: name.trim(), createdAt: DateTime.now()),
        mode: InsertMode.insertOrIgnore,
      );

  Future<bool> renameShelf(int id, String name) async {
    final taken = await (_db.select(_db.shelves)..where((s) => s.name.equals(name.trim()) & s.id.equals(id).not())).getSingleOrNull();
    if (taken != null) return false;
    await (_db.update(_db.shelves)..where((s) => s.id.equals(id))).write(ShelvesCompanion(name: Value(name.trim())));
    return true;
  }

  Future<void> deleteShelf(int id) => (_db.delete(_db.shelves)..where((s) => s.id.equals(id))).go();

  Future<void> setOnShelf(int shelf, Iterable<String> books, bool on) => _db.batch((batch) {
    if (on) {
      batch.insertAll(_db.shelfEntries, [for (final book in books) ShelfEntriesCompanion.insert(shelf: shelf, book: book)], mode: InsertMode.insertOrIgnore);
    } else {
      batch.deleteWhere(_db.shelfEntries, (e) => e.shelf.equals(shelf) & e.book.isIn(books));
    }
  });

  // Marks --------------------------------------------------------------------

  Stream<List<Mark>> watchMarks(String book) =>
      (_db.select(_db.marks)
            ..where((m) => m.book.equals(book))
            ..orderBy([(m) => OrderingTerm(expression: m.section), (m) => OrderingTerm(expression: m.start)]))
          .watch();
  Stream<List<Mark>> watchAllMarks() => (_db.select(_db.marks)..orderBy([(m) => OrderingTerm(expression: m.createdAt, mode: OrderingMode.desc)])).watch();

  Future<Mark> addMark({
    required String book,
    String? color,
    required int section,
    required int start,
    required int end,
    required String quote,
    String note = '',
    String? chapterTitle,
  }) => _db
      .into(_db.marks)
      .insertReturning(
        MarksCompanion.insert(
          book: book,
          color: Value(color),
          section: section,
          start: start,
          end: end,
          quote: quote,
          note: Value(note),
          chapterTitle: Value(chapterTitle),
          createdAt: DateTime.now(),
        ),
      );

  Future<void> editMark(int id, {String? color, String? note}) => (_db.update(_db.marks)..where((m) => m.id.equals(id))).write(
    MarksCompanion(color: color == null ? const Value.absent() : Value(color), note: note == null ? const Value.absent() : Value(note)),
  );
  Future<void> removeMark(int id) => (_db.delete(_db.marks)..where((m) => m.id.equals(id))).go();

  // Reading time ---------------------------------------------------------------

  Stream<List<ReadingSession>> watchSessions() =>
      (_db.select(_db.sessions)..orderBy([(s) => OrderingTerm(expression: s.startedAt, mode: OrderingMode.desc)])).watch();
  Future<void> addSession(String book, DateTime startedAt, int seconds, int pages) =>
      _db.into(_db.sessions).insert(SessionsCompanion.insert(book: book, startedAt: startedAt, seconds: seconds, pages: pages));

  // Layout cache ----------------------------------------------------------------

  Future<List<int>?> pageCounts(String book, String layout) async {
    final row = await (_db.select(_db.layoutCaches)..where((c) => c.book.equals(book) & c.layout.equals(layout))).getSingleOrNull();
    return row?.counts.split(',').map(int.parse).toList();
  }

  Future<void> savePageCounts(String book, String layout, List<int> counts) =>
      _db.into(_db.layoutCaches).insertOnConflictUpdate(LayoutCachesCompanion.insert(book: book, layout: layout, counts: counts.join(',')));
}

final libraryProvider = Provider<LibraryRepository>((ref) => LibraryRepository(ref.watch(databaseProvider), ref.watch(libraryFilesProvider)));

final booksProvider = StreamProvider<List<Book>>((ref) => ref.watch(libraryProvider).watchBooks());
final shelvesProvider = StreamProvider<List<Shelf>>((ref) => ref.watch(libraryProvider).watchShelves());
final shelfEntriesProvider = StreamProvider<List<ShelfEntry>>((ref) => ref.watch(libraryProvider).watchShelfEntries());
final bookProvider = StreamProvider.autoDispose.family<Book?, String>((ref, id) => ref.watch(libraryProvider).watchBook(id));
final marksProvider = StreamProvider.autoDispose.family<List<Mark>, String>((ref, book) => ref.watch(libraryProvider).watchMarks(book));
final allMarksProvider = StreamProvider.autoDispose<List<Mark>>((ref) => ref.watch(libraryProvider).watchAllMarks());
final sessionsProvider = StreamProvider.autoDispose<List<ReadingSession>>((ref) => ref.watch(libraryProvider).watchSessions());

// What the library screen shows ---------------------------------------------------

enum LibrarySort {
  opened('Last read'),
  added('Date added'),
  title('Title'),
  author('Author'),
  progress('Progress');

  const LibrarySort(this.label);
  final String label;
}

/// The part of the library on show: one of the built-in groups or a shelf.
sealed class LibraryGroup {
  const LibraryGroup();
}

enum BuiltInGroup { all, reading, unread, finished, favourites }

class BuiltIn extends LibraryGroup {
  const BuiltIn(this.group);
  final BuiltInGroup group;

  @override
  bool operator ==(Object other) => other is BuiltIn && other.group == group;
  @override
  int get hashCode => group.hashCode;
}

class OnShelf extends LibraryGroup {
  const OnShelf(this.id);
  final int id;

  @override
  bool operator ==(Object other) => other is OnShelf && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

class LibraryView {
  const LibraryView({this.sort = LibrarySort.opened, this.asList = false, this.formats = const {}, this.group = const BuiltIn(BuiltInGroup.all)});
  final LibrarySort sort;
  final bool asList;
  final Set<String> formats;
  final LibraryGroup group;

  LibraryView copyWith({LibrarySort? sort, bool? asList, Set<String>? formats, LibraryGroup? group}) =>
      LibraryView(sort: sort ?? this.sort, asList: asList ?? this.asList, formats: formats ?? this.formats, group: group ?? this.group);
}

class LibraryViewNotifier extends Notifier<LibraryView> {
  @override
  LibraryView build() {
    final saved = ref.read(initialPreferencesProvider);
    return LibraryView(sort: LibrarySort.values.asNameMap()[saved['library_sort']] ?? LibrarySort.opened, asList: saved['library_list'] == 'true');
  }

  void sortBy(LibrarySort sort) {
    state = state.copyWith(sort: sort);
    ref.read(preferenceStoreProvider).write('library_sort', sort.name);
  }

  void showAsList(bool value) {
    state = state.copyWith(asList: value);
    ref.read(preferenceStoreProvider).write('library_list', '$value');
  }

  void toggleFormat(String format) =>
      state = state.copyWith(formats: state.formats.contains(format) ? ({...state.formats}..remove(format)) : {...state.formats, format});
  void clearFormats() => state = state.copyWith(formats: const {});
  void show(LibraryGroup group) => state = state.copyWith(group: group);
}

final libraryViewProvider = NotifierProvider<LibraryViewNotifier, LibraryView>(LibraryViewNotifier.new);

final visibleBooksProvider = Provider<List<Book>>((ref) {
  final books = ref.watch(booksProvider).value ?? const [];
  final entries = ref.watch(shelfEntriesProvider).value ?? const [];
  return arrange(books, ref.watch(libraryViewProvider), entries);
});

/// Filters and sorts for [view]. Books missing the sorted value go last.
List<Book> arrange(List<Book> books, LibraryView view, List<ShelfEntry> entries) {
  final onShelf = switch (view.group) {
    OnShelf(:final id) => {
      for (final e in entries)
        if (e.shelf == id) e.book,
    },
    BuiltIn() => const <String>{},
  };
  final bool Function(Book) inGroup = switch (view.group) {
    BuiltIn(:final group) => switch (group) {
      BuiltInGroup.all => (_) => true,
      BuiltInGroup.reading => (b) => b.openedAt != null && b.finishedAt == null,
      BuiltInGroup.unread => (b) => b.openedAt == null && b.finishedAt == null,
      BuiltInGroup.finished => (b) => b.finishedAt != null,
      BuiltInGroup.favourites => (b) => b.favourite,
    },
    OnShelf() => (b) => onShelf.contains(b.id),
  };
  int byTitle(Book a, Book b) => compareNatural(a.sortTitle, b.sortTitle);
  int latest(DateTime? a, DateTime? b) => a == null ? (b == null ? 0 : 1) : (b == null ? -1 : b.compareTo(a));
  final int Function(Book, Book) order = switch (view.sort) {
    LibrarySort.opened => (a, b) => latest(a.openedAt, b.openedAt) != 0 ? latest(a.openedAt, b.openedAt) : b.addedAt.compareTo(a.addedAt),
    LibrarySort.added => (a, b) => b.addedAt.compareTo(a.addedAt),
    LibrarySort.title => byTitle,
    LibrarySort.author =>
      (a, b) => a.author == null || b.author == null
          ? (a.author == b.author ? 0 : (a.author == null ? 1 : -1))
          : surnameKey(a.author!).compareTo(surnameKey(b.author!)),
    LibrarySort.progress => (a, b) => b.progress.compareTo(a.progress),
  };
  return books.where((b) => inGroup(b) && (view.formats.isEmpty || view.formats.contains(b.format))).toList()..sort((a, b) {
    final first = order(a, b);
    return first != 0 ? first : byTitle(a, b);
  });
}

/// "Lewis Carroll" sorts under Carroll; "Carroll, Lewis" already does.
String surnameKey(String author) {
  final first = author.split(RegExp(r',\s(?=\S+\s)|;|&')).first.trim();
  if (first.contains(',')) return first.toLowerCase();
  final parts = first.split(' ');
  return '${parts.last} ${parts.take(parts.length - 1).join(' ')}'.trim().toLowerCase();
}

/// Matches every word of [query] against title, author, publisher and file name.
List<Book> searchBooks(List<Book> books, String query) {
  final words = foldText(query).split(' ').where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return const [];
  return books.where((b) {
    final text = foldText('${b.title} ${b.author ?? ''} ${b.publisher ?? ''} ${b.isbn ?? ''} ${b.fileName} ${b.format}');
    return words.every(text.contains);
  }).toList()..sort((a, b) => compareNatural(a.sortTitle, b.sortTitle));
}

/// Lower case without Latin accents, so "bronte" finds "Brontë".
String foldText(String text) {
  final out = StringBuffer();
  for (final c in text.toLowerCase().runes) {
    out.writeCharCode(foldRune(c));
  }
  return out.toString();
}

int foldRune(int c) {
  if (c < 0xC0) return c == 0xA0 ? 32 : c;
  if (c == 0x2019 || c == 0x2018) return 0x27;
  if (c == 0x201C || c == 0x201D) return 0x22;
  if (c > 0x17F) return c;
  const from = 'àáâãäåāăąçćĉċčďđèéêëēĕėęěĝğġģĥħìíîïĩīĭįıĵķĺļľŀłñńņňòóôõöøōŏőŕŗřśŝşšţťŧùúûüũūŭůűųŵýÿŷźżž';
  const to = 'aaaaaaaaacccccddeeeeeeeeegggghhiiiiiiiiijklllllnnnnooooooooorrrsssstttuuuuuuuuuuwyyyzzz';
  final i = from.indexOf(String.fromCharCode(c));
  return i < 0 ? c : to.codeUnitAt(i);
}
