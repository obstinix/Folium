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
  Directory get fonts => Directory(p.join(root.path, 'fonts'));
  Directory get converted => Directory(p.join(root.path, 'converted'));
  Directory bookFolder(String id) => Directory(p.join(root.path, 'books', id));

  File resolve(String relative) => File(p.join(root.path, p.joinAll(p.posix.split(relative))));
  String relative(String absolute) => p.posix.joinAll(p.split(p.relative(absolute, from: root.path)));

  Future<void> prepare() async {
    for (final dir in [root, scratch, converted, Directory(p.join(root.path, 'books'))]) {
      await dir.create(recursive: true);
    }
  }

  /// Deletes book folders that never made it into the database because the app
  /// was stopped during an import. Runs at start-up, before any new import.
  Future<void> removeLeftovers(AppDatabase database) async {
    final known = {for (final book in await database.select(database.books).get()) book.id};
    await for (final entry in Directory(p.join(root.path, 'books')).list()) {
      if (entry is Directory && !known.contains(p.basename(entry.path))) await entry.delete(recursive: true);
    }
  }
}
