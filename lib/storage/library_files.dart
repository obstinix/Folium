import 'dart:io';

import 'package:path/path.dart' as p;

import 'database.dart';

/// Where Rubrium keeps its files. Everything is private to the app.
class LibraryFiles {
  LibraryFiles({required this.root, required this.scratch});

  /// Private app storage: originals, covers, converted PDFs, the database.
  final Directory root;

  /// Space the system may clear at any time.
  final Directory scratch;

  File get database => File(p.join(root.path, 'rubrium.sqlite'));

  /// A database that could not be read, until its contents have been moved.
  File get damaged => File(p.join(root.path, 'damaged.sqlite'));

  /// Books whose record was lost, on their way back into the library.
  Directory get returning => Directory(p.join(root.path, 'returning'));
  Directory get _books => Directory(p.join(root.path, 'books'));
  Directory get fonts => Directory(p.join(root.path, 'fonts'));
  Directory get converted => Directory(p.join(root.path, 'converted'));
  Directory bookFolder(String id) => Directory(p.join(root.path, 'books', id));

  File resolve(String relative) => File(p.join(root.path, p.joinAll(p.posix.split(relative))));
  String relative(String absolute) => p.posix.joinAll(p.split(p.relative(absolute, from: root.path)));

  Future<void> prepare() async {
    for (final dir in [root, scratch, converted, _books]) {
      await dir.create(recursive: true);
    }
  }

  Future<bool> hasBooks() async => !await _books.list().isEmpty;

  /// Moves the database out of the way, with the changes SQLite keeps beside it.
  Future<void> setDatabaseAside() async {
    for (final suffix in ['-wal', '-shm', '']) {
      final file = File('${database.path}$suffix'), target = File('${damaged.path}$suffix');
      if (await target.exists()) await target.delete();
      if (await file.exists()) await file.rename(target.path);
    }
    // Without a database there is nothing to read, but the books must return.
    if (!await damaged.exists()) await damaged.create();
  }

  /// Takes the originals of books that [database] does not know, so that they
  /// can be imported again, and closes the repair.
  Future<void> returnLostBooks(AppDatabase database) async {
    final known = {for (final book in await database.select(database.books).get()) book.id};
    await returning.create();
    await for (final folder in _books.list()) {
      if (folder is! Directory || known.contains(p.basename(folder.path))) continue;
      await for (final file in folder.list()) {
        if (p.basenameWithoutExtension(file.path) == 'original') {
          await file.rename(p.join(returning.path, '${p.basename(folder.path)}${p.extension(file.path)}'));
        }
      }
    }
    for (final suffix in ['-wal', '-shm', '']) {
      final file = File('${damaged.path}$suffix');
      if (await file.exists()) await file.delete();
    }
  }

  /// Deletes book folders that never made it into the database because the app
  /// was stopped during an import. Runs at start-up, before any new import.
  Future<void> removeLeftovers(AppDatabase database) async {
    final known = {for (final book in await database.select(database.books).get()) book.id};
    await for (final entry in _books.list()) {
      if (entry is Directory && !known.contains(p.basename(entry.path))) await entry.delete(recursive: true);
    }
  }
}
