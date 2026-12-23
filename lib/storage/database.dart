import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'database.g.dart';

/// More pages without text than any chapter has: a position before them all.
const fromStart = 1 << 20;

@DataClassName('Book')
class Books extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get sortTitle => text()();
  TextColumn get author => text().nullable()();
  TextColumn get publisher => text().nullable()();
  TextColumn get published => text().nullable()();
  TextColumn get language => text().nullable()();
  TextColumn get isbn => text().nullable()();
  TextColumn get description => text().nullable()();

  TextColumn get format => text()();
  TextColumn get fileName => text()();

  /// Paths are relative to the library folder: iOS moves the app container
  /// between updates, so absolute paths would break.
  TextColumn get filePath => text()();
  TextColumn get readingPath => text().nullable()();
  TextColumn get coverPath => text().nullable()();
  RealColumn get coverAspect => real().withDefault(const Constant(0.68))();
  IntColumn get sizeBytes => integer()();
  TextColumn get checksum => text().unique()();
  BoolColumn get reflowable => boolean()();
  IntColumn get pageCount => integer().nullable()();

  BoolColumn get favourite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get addedAt => dateTime()();
  DateTimeColumn get openedAt => dateTime().nullable()();
  DateTimeColumn get finishedAt => dateTime().nullable()();

  /// Reading position. For reflowable books [section] is a chapter and
  /// [offset] counts significant characters; otherwise [section] is the page.
  RealColumn get progress => real().withDefault(const Constant(0))();
  IntColumn get section => integer().withDefault(const Constant(0))();
  IntColumn get offset => integer().withDefault(const Constant(0))();

  /// Pages without text between the position and the character at [offset].
  /// The default stands for "from the very start".
  IntColumn get pictures => integer().withDefault(const Constant(fromStart))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Shelf')
class Shelves extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('ShelfEntry')
class ShelfEntries extends Table {
  IntColumn get shelf => integer().references(Shelves, #id, onDelete: KeyAction.cascade)();
  TextColumn get book => text().references(Books, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {shelf, book};
}

@TableIndex(name: 'marks_book', columns: {#book, #section, #start})
@DataClassName('Mark')
class Marks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get book => text().references(Books, #id, onDelete: KeyAction.cascade)();

  /// Null for a bookmark; otherwise the highlight colour's name.
  TextColumn get color => text().nullable()();
  IntColumn get section => integer()();
  IntColumn get start => integer()();

  /// End of the highlight. A bookmark ends as many places before [start] as
  /// there are pages without text between it and the character at [start].
  IntColumn get end => integer()();
  TextColumn get quote => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get chapterTitle => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

@TableIndex(name: 'sessions_started', columns: {#startedAt})
@DataClassName('ReadingSession')
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get book => text().references(Books, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get startedAt => dateTime()();
  IntColumn get seconds => integer()();
  IntColumn get pages => integer()();
}

enum ConversionStatus { queued, running, done, failed, cancelled, interrupted }

@DataClassName('Conversion')
class Conversions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get book => text().nullable().references(Books, #id, onDelete: KeyAction.setNull)();
  TextColumn get title => text()();
  TextColumn get format => text()();
  TextColumn get status => textEnum<ConversionStatus>()();

  /// The chosen page setup, so that an interrupted conversion can be repeated.
  TextColumn get options => text()();
  TextColumn get savedTo => text().nullable()();
  TextColumn get outputPath => text().nullable()();
  TextColumn get error => text().nullable()();
  IntColumn get pages => integer().nullable()();
  IntColumn get sizeBytes => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
}

class Preferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Page counts per chapter for one layout, so reopening a book is instant.
class LayoutCaches extends Table {
  TextColumn get book => text().references(Books, #id, onDelete: KeyAction.cascade)();
  TextColumn get layout => text()();
  TextColumn get counts => text()();

  @override
  Set<Column> get primaryKey => {book};
}

@DriftDatabase(tables: [Books, Shelves, ShelfEntries, Marks, Sessions, Conversions, Preferences, LayoutCaches])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  factory AppDatabase.file(File file) => AppDatabase(
    NativeDatabase.createInBackground(
      file,
      setup: (db) {
        db.execute('PRAGMA journal_mode = WAL');
        db.execute('PRAGMA synchronous = NORMAL');
        // What the reader deletes is overwritten, not only marked as free.
        db.execute('PRAGMA secure_delete = ON');
      },
    ),
  );

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.addColumn(books, books.pictures);
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
