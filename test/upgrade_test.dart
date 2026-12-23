import 'package:flutter_test/flutter_test.dart';
import 'package:rubrium/library/library_repository.dart';
import 'package:rubrium/storage/database.dart';

import 'support/harness.dart';

void main() {
  test('a library from the first version opens with its books and places', () async {
    final library = TestLibrary();
    await library.open();
    addTearDown(library.destroy);
    final book = await library.bring('sample.fb2');
    await library.container.read(libraryProvider).savePosition(book.id, section: 0, offset: 677, progress: 0.2);
    // Version 1 had no column for pictures.
    await library.db.customStatement('ALTER TABLE books DROP COLUMN pictures');
    await library.db.customStatement('PRAGMA user_version = 1');

    await library.restart();
    final after = (await library.container.read(libraryProvider).book(book.id))!;
    expect((after.offset, after.pictures, after.progress), (677, fromStart, 0.2));
  });
}
