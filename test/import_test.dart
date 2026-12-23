import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rubrium/core/format.dart';
import 'package:rubrium/files/importer.dart';
import 'package:rubrium/files/rtf.dart';
import 'package:rubrium/metadata/book_metadata.dart';
import 'package:rubrium/reader/engine_worker.dart';
import 'package:rubrium/storage/database.dart';
import 'package:rubrium/storage/library_files.dart';

final samples = Platform.environment['RUBRIUM_SAMPLES'] ?? 'test/samples';
final sources = '${Directory.current.path}/packages/rubrium_engine/native/.sources';

void main() {
  late Directory temp;
  late AppDatabase db;
  late LibraryFiles files;
  late Importer importer;

  setUp(() async {
    temp = Directory.systemTemp.createTempSync('rubrium_import');
    files = LibraryFiles(root: Directory('${temp.path}/root'), scratch: Directory('${temp.path}/scratch'));
    await files.prepare();
    db = AppDatabase(NativeDatabase(files.database));
    importer = Importer(db, files);
  });
  tearDown(() async {
    await db.close();
    temp.deleteSync(recursive: true);
  });

  Future<Book> bring(String path, {String? as}) async {
    final result = await importer.import(File(path), name: as);
    if (result is ImportFailed) fail('$path: ${result.failure}');
    return (result as Imported).book;
  }

  final cases = <(String, BookFormat, String, String?)>[
    ('alice.epub', BookFormat.epub, "Alice's Adventures in Wonderland", 'Lewis Carroll'),
    ('alice.azw3', BookFormat.azw3, "Alice's Adventures in Wonderland", 'Lewis Carroll'),
    ('alice.mobi', BookFormat.mobi, "Alice's Adventures in Wonderland", 'Lewis Carroll'),
    ('sample.fb2', BookFormat.fb2, 'Образец FB2', 'Anna Reader'),
    ('sample.rtf', BookFormat.rtf, 'RTF Sample', 'Anna Reader'),
    ('sample.ps', BookFormat.ps, 'Sample', null),
    ('sample.cbz', BookFormat.cbz, 'Sample', null),
    ('abomb.cbr', BookFormat.cbr, 'Abomb', null),
    ('sample.cbr', BookFormat.cbr, 'Sample', null),
    ('sample.xps', BookFormat.xps, 'Sample', null),
    ('sample.oxps', BookFormat.oxps, 'Sample', null),
  ];
  for (final (name, format, title, author) in cases) {
    test('imports $name', () async {
      if (!File('$samples/$name').existsSync()) return markTestSkipped('missing $name');
      final book = await bring('$samples/$name');
      expect(book.format, format.name);
      expect(book.title, title);
      expect(book.author, author);
      expect(files.resolve(book.coverPath!).lengthSync(), greaterThan(500));
      expect(files.resolve(book.filePath).existsSync(), isTrue);
      expect(File('$samples/$name').existsSync(), isTrue, reason: 'the original must stay');
    });
  }

  test('an AZW file is a Kindle book under another name', () async {
    final book = await bring('$samples/alice.mobi', as: 'alice.azw');
    expect((book.format, book.title), ('azw', "Alice's Adventures in Wonderland"));
    expect(files.resolve(book.readingPath!).existsSync(), isTrue);
  });

  test('imports DjVu', () async {
    final book = await bring('$sources/djvulibre-3.5.30/doc/djvu3spec.djvu');
    expect((book.format, book.reflowable, book.pageCount), ('djvu', false, 71));
  });

  test('FB2 metadata is complete', () async {
    final book = await bring('$samples/sample.fb2');
    expect((book.publisher, book.published, book.language, book.isbn), ('Rubrium Press', '2021', 'ru', '9780306406157'));
  });

  test('contents win over a wrong extension', () async {
    expect((await bring('$samples/sample.cbr', as: 'comic.cbz')).format, 'cbr');
    expect((await bring('$samples/alice.epub', as: 'book.pdf')).format, 'epub');
  });

  test('the same file is only added once', () async {
    final first = await bring('$samples/sample.cbz');
    final again = await importer.import(File('$samples/sample.cbz'), name: 'renamed.cbz');
    expect((again as AlreadyOwned).book.id, first.id);
    expect(await db.select(db.books).get(), hasLength(1));
  });

  test('refused files explain themselves and leave nothing behind', () async {
    File('${temp.path}/empty.pdf').createSync();
    File('${temp.path}/notes.txt').writeAsStringSync('plain text');
    final drm = await importer.import(File('$sources/libmobi-0.12/tests/samples/sample-drm-v1.mobi'));
    expect((drm as ImportFailed).failure.message, contains('DRM'));
    for (final path in ['$samples/corrupt.pdf', '$samples/corrupt.epub', '${temp.path}/empty.pdf', '${temp.path}/notes.txt']) {
      expect(await importer.import(File(path)), isA<ImportFailed>(), reason: path);
    }
    expect(Directory('${files.root.path}/books').listSync(), isEmpty);
    expect(await db.select(db.books).get(), isEmpty);
  });

  test('RTF keeps formatting, tables, pictures and unusual characters', () async {
    final html = convertRtf(File('$samples/sample.rtf').readAsBytesSync()).html;
    for (final piece in [
      'font-weight:bold">bold',
      'font-style:italic">italic',
      'color:#c80000">red text',
      'Café',
      '\u201Cquotes\u201D',
      'при',
      '<td>A1</td><td>B1</td>',
      'data:image/png;base64,',
    ]) {
      expect(html, contains(piece));
    }
    expect(html, isNot(contains('hidden text')));
    expect('<table>'.allMatches(html).length, 1);
    expect(() => convertRtf(Uint8List.fromList([1, 2, 3])), throwsFormatException);
    final book = await bring('$samples/sample.rtf');
    final worker = await EngineWorker.open(files.resolve(book.readingPath!).path, 'html');
    final text = await worker.run((d) => d.text(0, 0).substring(0, d.text(0, 0).length));
    expect(text, contains('Plain, bold, italic'));
    expect(text, isNot(contains('after a break')));
    final next = await worker.run((d) => d.text(0, 1).substring(0, d.text(0, 1).length));
    expect(next, startsWith('Second page after a break'));
    await worker.close();
  });

  test('oversized parts of a book are left out, not unpacked', () async {
    // The header of a picture of 60000 by 60000 dots, and nothing else.
    final cover = [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 234, 96, 0, 0, 234, 96, 8, 2, 0, 0, 0, 38, 124, 137, 119];
    for (final (name, padding) in [('cover', 0), ('details', 10 << 20)]) {
      final zip = Archive()
        ..addFile(ArchiveFile.string('mimetype', 'application/epub+zip'))
        ..addFile(
          ArchiveFile.string(
            'META-INF/container.xml',
            '<container xmlns="urn:oasis:names:tc:opendocument:xmlns:container"><rootfiles><rootfile full-path="a.opf"/></rootfiles></container>',
          ),
        )
        ..addFile(
          ArchiveFile.string(
            'a.opf',
            '<package xmlns="http://www.idpf.org/2007/opf"><metadata><title>Big</title></metadata><manifest><item id="c" href="c.png" media-type="image/png" properties="cover-image"/><item id="t" href="t.xhtml" media-type="application/xhtml+xml"/></manifest><spine><itemref idref="t"/></spine></package>${' ' * padding}',
          ),
        )
        ..addFile(ArchiveFile.bytes('c.png', cover))
        ..addFile(ArchiveFile.string('t.xhtml', '<html xmlns="http://www.w3.org/1999/xhtml"><body><p>Text</p></body></html>'));
      final file = File('${temp.path}/$name.epub')..writeAsBytesSync(ZipEncoder().encodeBytes(zip));
      expect(file.lengthSync(), lessThan(100000));
      final book = await bring(file.path);
      expect(book.coverPath, isNotNull, reason: 'the first page takes the place of the cover');
    }
  });

  test('metadata helpers', () {
    expect(findIsbn('urn:isbn:978-0-306-40615-7'), '9780306406157');
    expect(findIsbn('0-306-40615-2'), '0306406152');
    expect(findIsbn('1234567890123'), isNull);
    expect(titleFromFileName('the_great-book (1).epub'), 'The great-book');
    expect(sortKey('The Trial'), 'trial');
  });
}
