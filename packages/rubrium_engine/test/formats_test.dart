// Exercises every natively handled format against real documents.
// Samples are looked up in test/samples or RUBRIUM_SAMPLES; missing ones are skipped.
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:rubrium_engine/rubrium_engine.dart';
import 'package:test/test.dart';

final sources = '${Directory.current.path}/native/.sources';
final samples = Platform.environment['RUBRIUM_SAMPLES'] ?? '../../test/samples';
late Directory temp;

EngineDocument open(String path, String kind) {
  final doc = EngineDocument.open(path, kind);
  if (doc.isReflowable) {
    doc.layout(const PageLayout(width: 360, height: 640, fontSize: 16));
  }
  return doc;
}

int pages(EngineDocument doc) => [for (var c = 0; c < doc.chapterCount; c++) doc.pageCount(c)].fold(0, (a, b) => a + b);

String allText(EngineDocument doc, {int limit = 40}) {
  final out = StringBuffer();
  var n = 0;
  for (var c = 0; c < doc.chapterCount; c++) {
    for (var p = 0; p < doc.pageCount(c) && n < limit; p++, n++) {
      final text = doc.text(c, p);
      out.writeln(text.substring(0, text.length));
    }
  }
  return out.toString();
}

bool hasInk(EngineDocument doc, int c, int p) {
  final (w, h) = doc.pageSize(c, p);
  final image = doc.render(c, p, scale: 300 / w, x: 0, y: 0, width: 300, height: (h * 300 / w).round());
  return image.rgba.any((v) => v < 128);
}

List<int> uudecode(List<String> lines) => [
  for (final line in lines.skip(1).takeWhile((l) => l != 'end'))
    if (line.isNotEmpty)
      ...[
        for (var i = 1; i + 3 < line.length; i += 4)
          for (var bits = [0, 1, 2, 3].fold(0, (sum, k) => sum << 6 | (line.codeUnitAt(i + k) - 32) & 63), shift = 16; shift >= 0; shift -= 8)
            bits >> shift & 255,
      ].take((line.codeUnitAt(0) - 32) & 63),
];

void check(String path, String kind, {int minPages = 1, String? contains, bool ink = true}) {
  final file = File(path);
  if (!file.existsSync()) return markTestSkipped('missing sample $path');
  final doc = open(path, kind);
  addTearDown(doc.close);
  final count = pages(doc);
  expect(count, greaterThanOrEqualTo(minPages));
  if (ink) expect([for (var p = 0; p < doc.pageCount(0); p++) hasInk(doc, 0, p)], contains_(true));
  if (contains != null) expect(allText(doc), stringContainsInOrder([contains]));

  // Convert, reopen the PDF, and compare page count and text.
  final out = '${temp.path}/${file.uri.pathSegments.last}.pdf';
  doc.convertToPdf(out, title: 'T', author: 'A');
  final pdf = EngineDocument.open(out, 'pdf');
  addTearDown(pdf.close);
  expect(pages(pdf), count);
  expect(pdf.metadata()['title'], 'T');
  if (contains != null) expect(allText(pdf), stringContainsInOrder([contains]));
  expect(pdf.outline().length, doc.outline().length);
  // ignore: avoid_print
  print(
    '$kind ${file.uri.pathSegments.last}: $count pages, ${doc.outline().length} outline, ${file.lengthSync() ~/ 1024} KB -> ${File(out).lengthSync() ~/ 1024} KB',
  );
}

Matcher contains_(Object? v) => contains(v);

/// The page count after opening and laying out a book [times] times.
int layOutRepeatedly(String path, String kind, int times) {
  var count = 0;
  for (var i = 0; i < times; i++) {
    final doc = open(path, kind);
    count = pages(doc);
    doc.close();
  }
  return count;
}

void main() {
  setUpAll(() => temp = Directory.systemTemp.createTempSync('rubrium_engine'));
  tearDownAll(() {
    try {
      temp.deleteSync(recursive: true);
    } on FileSystemException {
      // Ghostscript does not close its files when it runs out of memory, and Windows then keeps them.
    }
  });

  test('EPUB', () => check('$samples/alice.epub', 'epub', minPages: 50, contains: 'Rabbit'));
  test('FB2 with Cyrillic', () => check('$samples/sample.fb2', 'fb2', minPages: 5, contains: 'Paragraph 3'));
  test('CBZ', () => check('$samples/sample.cbz', 'cbz', minPages: 12));
  group('a drawing keeps its shape', () {
    // Many ebooks wrap their cover in a drawing like the first one.
    const red = [221, 0, 0], blue = [0, 0, 221];
    for (final (name, size, (w, h), fills) in [
      ('sized in percent', 'width="100%" height="100%"', (360.0, 640.0), 'width'),
      ('sized in percent, on its side', 'width="100%" height="100%"', (800.0, 360.0), 'height'),
      ('sized by styles', 'style="width:100%;height:100%"', (360.0, 640.0), 'width'),
      ('with only a width', 'width="100%"', (360.0, 640.0), 'width'),
      ('smaller than the page', 'width="50%" height="50%"', (360.0, 640.0), 'half'),
      ('without a size', '', (360.0, 640.0), ''),
      ('with a size in pixels', 'width="120" height="180"', (360.0, 640.0), ''),
      ('told to stretch', 'width="100%" height="100%" preserveAspectRatio="none"', (360.0, 640.0), 'width'),
    ]) {
      test(name, () {
        final file = File('${temp.path}/drawing.xhtml')
          ..writeAsStringSync(
            '<html xmlns="http://www.w3.org/1999/xhtml"><head><title>T</title></head><body><div><svg xmlns="http://www.w3.org/2000/svg" $size viewBox="0 0 200 300"${size.contains('preserve') ? '' : ' preserveAspectRatio="xMidYMid meet"'}>'
            '<rect width="200" height="300" fill="#dd0000"/><circle cx="100" cy="150" r="80" fill="#0000dd"/></svg></div></body></html>',
          );
        final doc = EngineDocument.open(file.path, 'html')
          ..layout(PageLayout(width: w, height: h, fontSize: 16, css: '@page{margin:0}body{margin:0;text-align:justify}'));
        addTearDown(doc.close);
        expect(pages(doc), 1);
        final image = doc.render(0, 0, scale: 1, x: 0, y: 0, width: w.toInt(), height: h.toInt());
        (int, int, int, int) box(List<int> color) {
          var (left, top, right, bottom) = (9999, 9999, -1, -1);
          for (var y = 0; y < image.height; y++) {
            for (var x = 0; x < image.width; x++) {
              final at = (y * image.width + x) * 4;
              if ([0, 1, 2].any((k) => (image.rgba[at + k] - color[k]).abs() > 40)) continue;
              (left, top, right, bottom) = (x < left ? x : left, y < top ? y : top, x > right ? x : right, y > bottom ? y : bottom);
            }
          }
          return (left, top, right + 1, bottom + 1);
        }

        final (left, top, right, bottom) = box(red);
        expect((right - left) / (bottom - top), closeTo(2 / 3, 0.02), reason: 'the drawing is ${right - left} by ${bottom - top}');
        final (l, t, r, b) = box(blue);
        expect((r - l) / (b - t), closeTo(1, 0.03), reason: 'the circle is ${r - l} by ${b - t}');
        if (fills == 'width') expect(right - left, closeTo(w, 2));
        if (fills == 'half') expect(right - left, closeTo(w / 2, 2));
        if (fills == 'height') {
          expect(bottom - top, closeTo(h, 2));
          expect(left, closeTo(w - right, 2), reason: 'it stands in the middle');
        }
      });
    }
  });

  test('XPS', () => check('$samples/sample.xps', 'xps', minPages: 3, contains: 'Rubrium XPS sample page 2'));
  test('OXPS', () => check('$samples/sample.oxps', 'oxps', minPages: 3, contains: 'Rubrium XPS sample page 2'));
  test('DjVu book with text layer', () => check('$sources/djvulibre-3.5.30/doc/djvu3spec.djvu', 'djvu', minPages: 20, contains: 'DjVu'));

  for (final name in ['alice.azw3', 'alice.mobi']) {
    test('Kindle $name', () {
      if (!File('$samples/$name').existsSync()) return markTestSkipped('missing sample');
      final epub = '${temp.path}/$name.epub';
      kindleToEpub('$samples/$name', epub);
      check(epub, 'epub', minPages: 50, contains: 'Rabbit');
    });
  }

  for (final name in ['sample-cp1252', 'sample-ncx', 'sample-unicode-huffdic', 'sample-obfuscated-fonts', 'sample-multimedia']) {
    test('Kindle $name', () {
      final epub = '${temp.path}/$name.epub';
      kindleToEpub('$sources/libmobi-0.12/tests/samples/$name.mobi', epub);
      check(epub, 'epub');
    });
  }

  for (final name in ['sample-drm-v1', 'sample-drm_pidLTKULBB^5V-v2']) {
    test('DRM is refused: $name', () {
      final out = '${temp.path}/drm.epub';
      expect(
        () => kindleToEpub('$sources/libmobi-0.12/tests/samples/$name.mobi', out),
        throwsA(isA<EngineException>().having((e) => e.failure, 'failure', EngineFailure.drm)),
      );
      expect(File(out).existsSync(), isFalse);
    });
  }

  test('CBR', () {
    if (!File('$samples/abomb.cbr').existsSync()) return markTestSkipped('missing sample');
    final cbz = '${temp.path}/abomb.cbz';
    rarToCbz('$samples/abomb.cbr', cbz);
    check(cbz, 'cbz', minPages: 5);
  });

  test('CBR in the RAR5 format', () {
    if (!File('$samples/sample.cbr').existsSync()) return markTestSkipped('missing sample');
    final cbz = '${temp.path}/rar5.cbz';
    rarToCbz('$samples/sample.cbr', cbz);
    final doc = open(cbz, 'cbz');
    addTearDown(doc.close);
    expect(doc.pageCount(0), 5);
    expect(doc.pageSize(0, 0).$2 / doc.pageSize(0, 0).$1, closeTo(1.5, 0.01));
  });

  for (final name in ['rar4_encrypted', 'rar4_encrypted_filenames', 'rar5_encrypted', 'rar5_encrypted_filenames']) {
    test('a comic with a password is refused: $name', () {
      final encoded = File('$sources/libarchive-3.8.12/libarchive/test/test_read_format_$name.rar.uu');
      final rar = '${temp.path}/$name.cbr', cbz = '${temp.path}/$name.cbz';
      File(rar).writeAsBytesSync(uudecode(encoded.readAsLinesSync()));
      expect(() => rarToCbz(rar, cbz), throwsA(isA<EngineException>().having((e) => e.failure, 'failure', EngineFailure.password)));
      expect(File(cbz).existsSync(), isFalse);
    });
  }

  test('damaged files fail cleanly', () {
    for (final name in ['corrupt.pdf', 'corrupt.epub']) {
      expect(
        () {
          final doc = open('$samples/$name', name.split('.').last);
          try {
            if (pages(doc) == 0) throw const EngineException(EngineFailure.empty);
          } finally {
            doc.close();
          }
        },
        throwsA(isA<EngineException>()),
        reason: name,
      );
    }
    expect(() => kindleToEpub('$samples/corrupt.epub', '${temp.path}/x.epub'), throwsA(isA<EngineException>()));
    expect(() => rarToCbz('$samples/corrupt.pdf', '${temp.path}/x.cbz'), throwsA(isA<EngineException>()));
  });

  group('hostile files:', () {
    File write(String name, List<int> bytes) => File('${temp.path}/$name')..writeAsBytesSync(bytes);
    Matcher fails(EngineFailure why) => throwsA(isA<EngineException>().having((e) => e.failure, 'failure', why));

    test('an archive that unpacks to far too much is refused', () {
      // A TAR file may describe a hole of any size in a few bytes.
      final header = Uint8List(512);
      void put(int at, String text) => header.setAll(at, ascii.encode(text));
      put(0, 'page.png');
      put(100, '0000644\x000000000\x000000000\x0000000000000\x0000000000000\x00        S');
      put(257, 'ustar  ');
      put(386, '00620000000\x0000000000000');
      put(483, '00620000000');
      put(148, '${header.fold(0, (a, b) => a + b).toRadixString(8).padLeft(6, '0')}\x00');
      final bomb = write('bomb.cbr', [...header, ...Uint8List(1024)]);
      expect(bomb.lengthSync(), lessThan(2000));
      expect(() => rarToCbz(bomb.path, '${temp.path}/bomb.cbz'), fails(EngineFailure.tooLarge));
      expect(File('${temp.path}/bomb.cbz').existsSync(), isFalse);
    });

    test('a picture that needs more memory than allowed does not end the app', () {
      final pdf = write(
        'huge.pdf',
        ascii.encode(
          '%PDF-1.4\n1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n2 0 obj<</Type/Pages/Kids[3 0 R]/Count 1>>endobj\n'
          '3 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 200 200]/Contents 4 0 R/Resources<</XObject<</I 5 0 R>>>>/Annots[<</Type/Annot/Subtype/Link/Rect[-1e38 0 1e39 99999999999999999999999999999999999999999]/A<</S/URI/URI(https://example.org)>>>>]>>endobj\n'
          '4 0 obj<</Length 30>>stream\nq 200 0 0 200 0 0 cm /I Do Q  \nendstream endobj\n'
          '5 0 obj<</Type/XObject/Subtype/Image/Width 60000/Height 60000/BitsPerComponent 8/ColorSpace/DeviceRGB/Length 4>>stream\nabcd\nendstream endobj\ntrailer<</Root 1 0 R>>\n',
        ),
      );
      final doc = EngineDocument.open(pdf.path, 'pdf');
      addTearDown(doc.close);
      try {
        doc.render(0, 0, scale: 1, x: 0, y: 0, width: 200, height: 200);
      } on EngineException {
        // An error is as good as an empty page.
      }
      expect(doc.links(0, 0), everyElement(isA<PageLink>().having((l) => l.right.isFinite && l.bottom.isFinite, 'finite', isTrue)));
      expect(doc.pageCount(0), 1);
    });

    test('a DjVu page of absurd size is reduced', () {
      final djvu = write('huge.djvu', [
        ...ascii.encode('AT&TFORM'),
        0,
        0,
        0,
        22,
        ...ascii.encode('DJVUINFO'),
        0,
        0,
        0,
        10,
        255,
        255,
        255,
        255,
        24,
        0,
        44,
        1,
        22,
        1,
      ]);
      final doc = EngineDocument.open(djvu.path, 'djvu');
      addTearDown(doc.close);
      expect(doc.pageCount(0), 1);
      try {
        doc.convertToPdf('${temp.path}/huge.djvu.pdf');
      } on EngineException {
        // Nothing to see on this page, so either result will do.
      }
    });

    List<int> chunk(String id, List<int> data) => [
      ...ascii.encode(id),
      for (var i = 24; i >= 0; i -= 8) data.length >> i & 255,
      ...data,
      if (data.length.isOdd) 0,
    ];
    List<int> djvu(List<List<int>> chunks) => [
      ...ascii.encode('AT&T'),
      ...chunk('FORM', [
        ...ascii.encode('DJVU'),
        ...chunk('INFO', [0, 100, 0, 100, 24, 0, 44, 1, 22, 1]),
        for (final c in chunks) ...c,
      ]),
    ];
    for (final (name, chunks) in [
      (
        'claims a huge background',
        [
          chunk('BG44', [0, 100, 1, 2, 255, 255, 255, 255, 10, 0, 0, 0, 0]),
        ],
      ),
      ('includes a part whose name never ends', [chunk('INCL', ascii.encode('%0!'))]),
      ('includes a part from another folder', [chunk('INCL', ascii.encode('../../secret'))]),
      ('includes a part with a strange path', [chunk('INCL', ascii.encode('/../'))]),
      ('includes itself', [chunk('INCL', ascii.encode('itself.djvu'))]),
      (
        'holds text without end',
        [
          chunk('TXTa', [0, 0, 1, 65, 1, 1, ...List.filled(60, 255)]),
        ],
      ),
    ]) {
      test('a DjVu file that $name ends in a result', () {
        final file = write('itself.djvu', djvu(chunks));
        final clock = Stopwatch()..start();
        try {
          final doc = EngineDocument.open(file.path, 'djvu');
          try {
            doc.text(0, 0);
            doc.render(0, 0, scale: 1, x: 0, y: 0, width: 24, height: 24);
          } finally {
            doc.close();
          }
        } on EngineException {
          // Refusing it is fine.
        }
        expect(clock.elapsed, lessThan(const Duration(seconds: 5)));
      });
    }

    test('an archive with too many pages, or a huge file beside them, is refused', () {
      Uint8List entry(String name, {bool hole = false}) {
        final header = Uint8List(512);
        void put(int at, String text) => header.setAll(at, ascii.encode(text));
        put(0, name);
        put(100, '0000644\x000000000\x000000000\x0000000000000\x0000000000000\x00        ${hole ? 'S' : '0'}');
        put(257, 'ustar  ');
        if (hole) put(386, '00620000000\x0000000000000');
        if (hole) put(483, '00620000000');
        put(148, '${header.fold(0, (a, b) => a + b).toRadixString(8).padLeft(6, '0')}\x00');
        return header;
      }

      final many = BytesBuilder();
      for (var i = 0; i < 20001; i++) {
        many.add(entry('$i.png'));
      }
      many.add(Uint8List(1024));
      final beside = [...entry('readme.txt', hole: true), ...entry('1.png'), ...Uint8List(1024)];
      for (final (name, bytes) in [('many', many.takeBytes()), ('beside', beside)]) {
        expect(() => rarToCbz(write('$name.cbr', bytes).path, '${temp.path}/$name.cbz'), fails(EngineFailure.tooLarge), reason: name);
      }
    });

    test('a book cannot claim billions of pages', () {
      final book = write(
        'tall.xhtml',
        ascii.encode('<html xmlns="http://www.w3.org/1999/xhtml"><body><div style="height:1000000000000px">x</div></body></html>'),
      );
      final doc = open(book.path, 'xhtml');
      addTearDown(doc.close);
      expect(() => doc.pageCount(0), throwsA(isA<EngineException>()));
      expect(() => doc.pageStartOffset(0, 0), throwsA(isA<EngineException>()));
      expect(() => doc.convertToPdf('${temp.path}/tall.pdf'), fails(EngineFailure.tooLarge));
    });

    test('a DjVu file whose details never come does not wait for ever', () {
      // Its page needs a shared part, which needs another, which is missing.
      final file = write(
        'silent.djvu',
        base64Decode(
          'QVQmVEZPUk0AAADJREpWTURJUk0AAAA1gQADAAAATgAAAH4AAAC2///Zv5kePJAJPCFb4zi15hV0Oso/h7YLgWgGaivA8fgs9aOGsNcARk9STQAAAChESlZVSU5GTwAAAAoAZABkGAAsARYBSU5DTAAAAApzaGFyZWQuaWZmRk9STQAAADBESlZJSU5DTAAAAAVjLmlmZgBBTlRhAAAAFihtZXRhZGF0YSAodGl0bGUgIlQiKSlGT1JNAAAAF0RKVklJTkNMAAAAC21pc3NpbmcuaWZm',
        ),
      );
      final clock = Stopwatch()..start();
      final doc = EngineDocument.open(file.path, 'djvu');
      addTearDown(doc.close);
      expect(doc.metadata()['title'], isNull);
      try {
        doc.render(0, 0, scale: 1, x: 0, y: 0, width: 24, height: 24);
      } on EngineException {
        // Refusing it is fine.
      }
      expect(clock.elapsed, lessThan(const Duration(seconds: 20)));
    });

    test('PostScript is stopped in its closing steps too', () {
      final ps = write(
        'closing.ps',
        ascii.encode('%!PS\n<< /EndPage { exch pop 2 eq { { } loop } { true } ifelse } >> setpagedevice\n72 72 moveto 200 200 lineto stroke showpage\n'),
      );
      final clock = Stopwatch()..start();
      expect(
        () => postScriptToPdf(ps.path, '${temp.path}/closing.pdf', tempDir: temp.path, limit: const Duration(seconds: 1)),
        throwsA(isA<EngineException>().having((e) => e.detail, 'detail', contains('gave up'))),
      );
      expect(clock.elapsed, lessThan(const Duration(seconds: 25)));
      final next = write('next.ps', ascii.encode('%!PS\n72 72 moveto 200 200 lineto stroke showpage\n'));
      postScriptToPdf(next.path, '${temp.path}/next.pdf', tempDir: temp.path);
    }, timeout: const Timeout(Duration(minutes: 1)));

    test('PostScript cannot take all the memory', () {
      final ps = write('greedy.ps', ascii.encode('%!\n/keep 100000 array def 0 1 99999 { keep exch 65000 string put } for showpage\n'));
      final clock = Stopwatch()..start();
      expect(
        () => postScriptToPdf(ps.path, '${temp.path}/greedy.pdf', tempDir: temp.path, limit: const Duration(seconds: 60)),
        throwsA(isA<EngineException>().having((e) => e.detail, 'detail', contains('VMerror'))),
      );
      expect(clock.elapsed, lessThan(const Duration(seconds: 50)));
    });
  });

  test('several books are laid out at the same time', () async {
    final books = [('$samples/alice.epub', 'epub'), ('$samples/sample.fb2', 'fb2')];
    if (books.any((b) => !File(b.$1).existsSync())) return markTestSkipped('missing samples');
    final expected = [for (final (path, kind) in books) layOutRepeatedly(path, kind, 1)];
    final found = await Future.wait([
      for (var i = 0; i < 6; i++) Isolate.run(() => layOutRepeatedly(books[i % 2].$1, books[i % 2].$2, 6)),
    ]);
    expect(found, [for (var i = 0; i < 6; i++) expected[i % 2]]);
  });

  test('a cover wrapped in a drawing goes into a PDF as the picture it is', () {
    // Eight by twelve dots of dark grey.
    const picture =
        'data:image/jpeg;base64,/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAFA3PEY8MlBGQUZaVVBfeMiCeG5uePWvuZHI////////////////////////////////////////////////////wAALCAAMAAgBAREA/8QAFQABAQAAAAAAAAAAAAAAAAAAAAT/xAAUEAEAAAAAAAAAAAAAAAAAAAAA/9oACAEBAAA/AJh//9k=';
    String convert(String drawing) {
      final file = File('${temp.path}/cover.xhtml')
        ..writeAsStringSync(
          '<html xmlns="http://www.w3.org/1999/xhtml"><body><svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="100%" height="100%" viewBox="0 0 800 1200">$drawing</svg></body></html>',
        );
      final doc = EngineDocument.open(file.path, 'xhtml')
        ..layout(const PageLayout(width: 300, height: 600, fontSize: 16, css: '@page{margin:0}body{margin:0}'));
      final page = doc.render(0, 0, scale: 1, x: 0, y: 0, width: 300, height: 600);
      int grey(int x, int y) => page.rgba[(y * 300 + x) * 4];
      expect([grey(5, 5), grey(294, 444)], everyElement(lessThan(80)), reason: 'it fills the width');
      expect(grey(150, 456), greaterThan(240), reason: 'it keeps its shape');
      doc
        ..convertToPdf('${temp.path}/cover.pdf')
        ..close();
      return latin1.decode(File('${temp.path}/cover.pdf').readAsBytesSync());
    }

    expect(convert('<image width="800" height="1200" xlink:href="$picture"/>'), contains('/DCTDecode'));
    expect(convert('<rect width="800" height="1200" fill="#282828"/><image width="400" height="600" xlink:href="$picture"/>'), isNot(contains('/DCTDecode')));
  });

  test('a book asking for a font that is not there gets the reading font', () {
    setEngineFontDirectory('../../assets/fonts');
    addTearDown(() => setEngineFontDirectory(''));
    List<double> boxes(String family) {
      final file = File('${temp.path}/font.xhtml')
        ..writeAsStringSync(
          '<html xmlns="http://www.w3.org/1999/xhtml"><body><p style="font-family:$family">Waltz, bad nymph, for quick jigs vex</p></body></html>',
        );
      final doc = open(file.path, 'xhtml');
      final boxes = doc.text(0, 0).boxes.toList();
      doc.close();
      return boxes;
    }

    expect(boxes('Minion, serif'), boxes('Literata'));
    expect(boxes('Vollkorn, serif'), isNot(boxes('Literata')));
  });

  test('text in fixed sizes follows the chosen size', () {
    double width(String style, double size, {String html = '100%'}) {
      final file = File('${temp.path}/size.xhtml')
        ..writeAsStringSync(
          '<html xmlns="http://www.w3.org/1999/xhtml" style="font-size:$html"><body><div style="font-size:$style"><p>Measure</p></div></body></html>',
        );
      final doc = EngineDocument.open(file.path, 'xhtml')..layout(PageLayout(width: 800, height: 600, fontSize: size, css: '@page{margin:0}'));
      final text = doc.text(0, 0);
      doc.close();
      return text.boxes[4 * 6 + 2] - text.boxes[0];
    }

    for (final size in [12.0, 30.0]) {
      final normal = width('1em', size);
      for (final style in ['16px', '12pt', '1rem', '1pc']) {
        expect(width(style, size), closeTo(normal, 0.5), reason: '$style at $size');
      }
      expect(width('24px', size), closeTo(normal * 1.5, 0.5));
      expect(width('1.6rem', size, html: '62.5%'), closeTo(normal, 0.5));
    }
  });

  test('what the reader chose outranks a style on the element itself', () {
    bool dark(String declaration) {
      final file = File('${temp.path}/rank.xhtml')
        ..writeAsStringSync('<html xmlns="http://www.w3.org/1999/xhtml"><body><p style="color:#000">Measure</p></body></html>');
      final doc = EngineDocument.open(file.path, 'xhtml')
        ..layout(PageLayout(width: 200, height: 60, fontSize: 30, css: '@page{margin:0}html,body{background-color:#fff}p{$declaration}'));
      final page = doc.render(0, 0, scale: 1, x: 0, y: 0, width: 200, height: 60).rgba;
      doc.close();
      return page.any((v) => v < 60);
    }

    expect(dark('color:#ddd !important'), isFalse);
    expect(dark('color:#ddd'), isTrue);
  });

  test('words are split at the end of a line, but not beside an apostrophe', () {
    String lineEnds(String language, {String align = 'justify'}) {
      final file = File('${temp.path}/split.xhtml')
        ..writeAsStringSync(
          '<html xmlns="http://www.w3.org/1999/xhtml" $language><body><p style="text-align:$align">${'At eight o\u2019clock the sweetheart\u2019s benefactor couldn\u2019t remember everything about yesterday\'s conversation. ' * 6}</p></body></html>',
        );
      final doc = EngineDocument.open(file.path, 'xhtml');
      final found = StringBuffer();
      for (var width = 150.0; width < 300; width += 7) {
        doc.layout(PageLayout(width: width, height: 2000, fontSize: 16, css: '@page{margin:0}p{hyphens:auto}'));
        final text = String.fromCharCodes(doc.text(0, 0).codepoints);
        for (var at = text.indexOf('\u00AD'); at >= 0; at = text.indexOf('\u00AD', at + 1)) {
          found.write('${text.substring(at - 2, at)}-${text.substring(at + 1, at + 4)} ');
        }
      }
      doc.close();
      return found.toString();
    }

    final split = lineEnds('xml:lang="en"');
    expect(split, isNotEmpty);
    expect(split, isNot(matches(RegExp("['\u2019]-|-.?['\u2019]"))));
    expect(lineEnds('lang="en"'), split);
    expect(lineEnds(''), isEmpty);
    expect(lineEnds('lang="en"', align: 'center'), isEmpty);
  });

  test('links keep their place, and a broken one does not cost the others', () {
    String link(String rect, String action) => '<</Type/Annot/Subtype/Link/Rect[$rect]/A<</S/URI/URI($action)>>>>';
    final file = File('${temp.path}/links.pdf')
      ..writeAsStringSync(
        '%PDF-1.4\n1 0 obj<</Type/Catalog/Pages 2 0 R/URI<</Base()>>/Outlines 4 0 R>>endobj\n2 0 obj<</Type/Pages/Kids[3 0 R]/Count 1>>endobj\n'
        '3 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 200 200]/Annots[${link('0.5 0.25 100 100', 'https://example.org')}${link('1 1 9 9', '#page=999999&zoom=100,0,0')}${link('2 2 9 9', 'https://example.com')}]>>endobj\n'
        '4 0 obj<</Type/Outlines/First 5 0 R/Last 5 0 R/Count 1>>endobj\n5 0 obj<</Title(Nowhere)/Parent 4 0 R/A<</S/URI/URI(#page=999999&view=Fit)>>>>endobj\ntrailer<</Root 1 0 R>>\n',
      );
    final doc = EngineDocument.open(file.path, 'pdf');
    addTearDown(doc.close);
    final links = doc.links(0, 0);
    expect(links.map((l) => l.uri), containsAll(['https://example.org', 'https://example.com']));
    expect(links.first.left, closeTo(0.5, 0.001));
    doc.convertToPdf('${temp.path}/links-out.pdf');
    final copy = EngineDocument.open('${temp.path}/links-out.pdf', 'pdf');
    addTearDown(copy.close);
    expect(copy.outline().single.title, 'Nowhere');
  });

  test('positions survive a change of layout', () {
    final doc = open('$samples/alice.epub', 'epub');
    addTearDown(doc.close);
    var chapter = 0;
    while (doc.pageCount(chapter) < 6) {
      chapter++;
    }
    String firstWords(int page) {
      final t = doc.text(chapter, page);
      return String.fromCharCodes(t.codepoints.where(PageText.isSignificant)).substring(0, 24);
    }

    final offset = doc.pageStartOffset(chapter, 4);
    final words = firstWords(4);
    doc.layout(const PageLayout(width: 500, height: 500, fontSize: 27));
    final page = doc.pageForOffset(chapter, offset);
    final t = doc.text(chapter, page);
    final significant = String.fromCharCodes(t.codepoints.where(PageText.isSignificant));
    expect(significant.indexOf(words), offset - doc.pageStartOffset(chapter, page));
  });

  test('page breaks inside a chapter start a new page', () {
    final html = '${temp.path}/breaks.html';
    File(html).writeAsStringSync(
      '<!DOCTYPE html><html><body style="margin:2em"><a id="top"></a><div style="page-break-before:always"><p>one</p></div>'
      '<p style="page-break-before:always">two</p><div style="height:2em"><br/><br/></div><p style="page-break-before:always"><br/></p>'
      '<div style="page-break-before:always"><table><tr><td>three</td></tr></table></div><p>four</p></body></html>',
    );
    final doc = open(html, 'html');
    addTearDown(doc.close);
    String page(int p) => doc.text(0, p).substring(0, doc.text(0, p).length).trim();
    expect([for (var p = 0; p < doc.pageCount(0); p++) page(p)], ['one', 'two', 'three\nfour']);
  });

  test('every page can be found again, with or without text', () {
    const picture =
        '<p style="page-break-before:always"><img width="50" height="50" alt="" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=="/></p>';
    const text = '<p style="page-break-before:always">Words here</p>';
    final html = '${temp.path}/pictures.html';
    File(html).writeAsStringSync('<!DOCTYPE html><html><body>$picture$picture$text$text$picture$picture$picture$text$picture$picture</body></html>');
    final doc = open(html, 'html');
    addTearDown(doc.close);
    expect(doc.pageCount(0), 10);
    expect([for (var p = 0; p < 10; p++) doc.picturesAfter(0, p)], [2, 1, 0, 0, 3, 2, 1, 0, 2, 1]);
    for (var p = 0; p < 10; p++) {
      expect(doc.pageForOffset(0, doc.pageStartOffset(0, p), pictures: doc.picturesAfter(0, p)), p);
    }
    expect(doc.pageForOffset(0, 0, pictures: 1 << 20), 0);
  });

  test('cancelling a conversion leaves no file', () {
    final doc = open('$samples/alice.epub', 'epub');
    addTearDown(doc.close);
    final progress = EngineProgress()..cancel();
    addTearDown(progress.dispose);
    final out = '${temp.path}/cancelled.pdf';
    expect(() => doc.convertToPdf(out, progress: progress), throwsA(isA<EngineException>().having((e) => e.failure, 'failure', EngineFailure.cancelled)));
    expect(File(out).existsSync(), isFalse);
  });

  group('PostScript', () {
    void write(String path, String text) => File(path).writeAsStringSync(text);
    void convert(String from, String to, {Duration limit = const Duration(minutes: 1)}) => postScriptToPdf(from, to, tempDir: temp.path, limit: limit);

    test('keeps pages, text and page size', () {
      if (!File('$samples/sample.ps').existsSync()) return markTestSkipped('missing sample');
      final pdf = '${temp.path}/100% ps é.pdf';
      convert('$samples/sample.ps', pdf);
      check(pdf, 'pdf', minPages: 2, contains: 'Second page');
    });

    test('EPS is cropped to its bounding box', () {
      final eps = '${temp.path}/figure.eps', pdf = '${temp.path}/figure.pdf';
      write(
        eps,
        '%!PS-Adobe-3.0 EPSF-3.0\n%%BoundingBox: 100 100 300 200\n/Times-Roman findfont 24 scalefont setfont\n'
        '110 150 moveto (Cropped figure) show\nshowpage\n%%EOF\n',
      );
      convert(eps, pdf);
      final doc = open(pdf, 'pdf');
      final page = doc.pageSize(0, 0);
      expect([page.$1.round(), page.$2.round()], [200, 100]);
      doc.close();
    });

    test('a faulty program is reported, and the next file still works', () {
      final bad = '${temp.path}/bad.ps', good = '${temp.path}/good.ps';
      write(bad, '%!PS\nthisoperatordoesnotexist\nshowpage\n');
      write(good, '%!PS\n72 72 moveto 200 200 lineto stroke showpage\n');
      expect(() => convert(bad, '${temp.path}/bad.pdf'), throwsA(isA<EngineException>().having((e) => e.failure, 'failure', EngineFailure.corrupt)));
      convert(good, '${temp.path}/good.pdf');
      expect(File('${temp.path}/good.pdf').lengthSync(), greaterThan(500));
    });

    for (final (name, program) in [('loops', '{ } loop'), ('ignores errors', '{ { { } loop } stopped pop } loop')]) {
      test('an endless program that $name is stopped', () {
        final endless = '${temp.path}/endless.ps';
        write(endless, '%!PS\n$program\n');
        expect(
          () => convert(endless, '${temp.path}/endless.pdf', limit: const Duration(seconds: 1)),
          throwsA(isA<EngineException>().having((e) => e.detail, 'detail', contains('gave up'))),
        );
      });
    }

    test('a program cannot read or write other files', () {
      final secret = '${temp.path}/secret.txt', target = '${temp.path}/written.txt';
      write(secret, 'private');
      for (final (name, program) in [
        ('read', '($secret) (r) file pop'),
        ('read by name', '(%os%$secret) (r) file pop'),
        ('run', '($secret) run'),
        ('write', '($target) (w) file closefile'),
        ('append', '($secret) (a) file (changed) writestring'),
        ('delete', '($secret) deletefile'),
        ('rename', '($secret) ($target) renamefile'),
        ('pipe', '(%pipe%echo) (r) file pop'),
        ('pipe out', '(%pipe%echo) (w) file pop'),
        ('piped output', '<< /OutputFile (%pipe%echo) >> setpagedevice'),
        ('unlock', '<< /LockSafetyParams false >> setpagedevice ($secret) (r) file pop'),
        ('permit', '<< /PermitFileReading [(*)] >> setuserparams ($secret) (r) file pop'),
        ('old way out', 'systemdict /.setsafe undef .locksafe ($secret) (r) file pop'),
      ]) {
        final file = '${temp.path}/$name.ps';
        write(file, '%!PS\n${program.replaceAll(r'\', '/')}\nshowpage\n');
        expect(() => convert(file, '${temp.path}/$name.pdf'), throwsA(isA<EngineException>()), reason: name);
      }
      // Asking for another output is not an error; it has no effect.
      write('${temp.path}/second.ps', '%!PS\n<< /OutputFile (${target.replaceAll(r'\', '/')}) >> setpagedevice showpage\n');
      convert('${temp.path}/second.ps', '${temp.path}/second.pdf');
      expect(File(target).existsSync(), isFalse);
      expect(File(secret).readAsStringSync(), 'private');
    });
  });
}
