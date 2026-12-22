import 'dart:io';

import 'package:path/path.dart' as p;

/// Where Folium keeps its files. Everything is private to the app.
class LibraryFiles {
  LibraryFiles({required this.root, required this.scratch});

  /// Backed-up app storage: originals, covers, converted PDFs, the database.
  final Directory root;

  /// Space the system may clear at any time.
  final Directory scratch;

  File get database => File(p.join(root.path, 'folium.sqlite'));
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
}
