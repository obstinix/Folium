// Exercises every natively handled format against real documents.
// Samples are looked up in test/samples or RUBRIUM_SAMPLES; missing ones are skipped.
import 'dart:io';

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
              for (var bits = [0, 1, 2, 3].fold(0, (sum, k) => sum << 6 | (line.codeUnitAt(i + k) - 32) & 63), shift = 16; shift >= 0; shift -= 8) bits >> shift & 255,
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
  print('$kind ${file.uri.pathSegments.last}: $count pages, ${doc.outline().length} outline, ${file.lengthSync() ~/ 1024} KB -> ${File(out).lengthSync() ~/ 1024} KB');
}

Matcher contains_(Object? v) => contains(v);

void main() {
  setUpAll(() => temp = Directory.systemTemp.createTempSync('rubrium_engine'));
  tearDownAll(() => temp.deleteSync(recursive: true));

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
    ]) {
      test(name, () {
        final file = File('${temp.path}/drawing.xhtml')
          ..writeAsStringSync('<html xmlns="http://www.w3.org/1999/xhtml"><head><title>T</title></head><body><div><svg xmlns="http://www.w3.org/2000/svg" $size viewBox="0 0 200 300" preserveAspectRatio="xMidYMid meet">'
              '<rect width="200" height="300" fill="#dd0000"/><circle cx="100" cy="150" r="80" fill="#0000dd"/></svg></div></body></html>');
        final doc = EngineDocument.open(file.path, 'html')..layout(PageLayout(width: w, height: h, fontSize: 16, css: '@page{margin:0}body{margin:0;text-align:justify}'));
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
      expect(() => kindleToEpub('$sources/libmobi-0.12/tests/samples/$name.mobi', out), throwsA(isA<EngineException>().having((e) => e.failure, 'failure', EngineFailure.drm)));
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
      expect(() {
        final doc = open('$samples/$name', name.split('.').last);
        try {
          if (pages(doc) == 0) throw const EngineException(EngineFailure.empty);
        } finally {
          doc.close();
        }
      }, throwsA(isA<EngineException>()), reason: name);
    }
    expect(() => kindleToEpub('$samples/corrupt.epub', '${temp.path}/x.epub'), throwsA(isA<EngineException>()));
    expect(() => rarToCbz('$samples/corrupt.pdf', '${temp.path}/x.cbz'), throwsA(isA<EngineException>()));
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
    File(html).writeAsStringSync('<!DOCTYPE html><html><body style="margin:2em"><a id="top"></a><div style="page-break-before:always"><p>one</p></div>'
        '<p style="page-break-before:always">two</p><div style="height:2em"><br/><br/></div><p style="page-break-before:always"><br/></p>'
        '<div style="page-break-before:always"><table><tr><td>three</td></tr></table></div><p>four</p></body></html>');
    final doc = open(html, 'html');
    addTearDown(doc.close);
    String page(int p) => doc.text(0, p).substring(0, doc.text(0, p).length).trim();
    expect([for (var p = 0; p < doc.pageCount(0); p++) page(p)], ['one', 'two', 'three\nfour']);
  });

  test('every page can be found again, with or without text', () {
    const picture = '<p style="page-break-before:always"><img width="50" height="50" alt="" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=="/></p>';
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
    void convert(String from, String to, {Duration limit = const Duration(minutes: 1)}) =>
        postScriptToPdf(from, to, tempDir: temp.path, limit: limit);

    test('keeps pages, text and page size', () {
      if (!File('$samples/sample.ps').existsSync()) return markTestSkipped('missing sample');
      final pdf = '${temp.path}/100% ps é.pdf';
      convert('$samples/sample.ps', pdf);
      check(pdf, 'pdf', minPages: 2, contains: 'Second page');
    });

    test('EPS is cropped to its bounding box', () {
      final eps = '${temp.path}/figure.eps', pdf = '${temp.path}/figure.pdf';
      write(eps, '%!PS-Adobe-3.0 EPSF-3.0\n%%BoundingBox: 100 100 300 200\n/Times-Roman findfont 24 scalefont setfont\n'
          '110 150 moveto (Cropped figure) show\nshowpage\n%%EOF\n');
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
        expect(() => convert(endless, '${temp.path}/endless.pdf', limit: const Duration(seconds: 1)),
            throwsA(isA<EngineException>().having((e) => e.detail, 'detail', contains('gave up'))));
      });
    }

    test('a program cannot read or write other files', () {
      final secret = '${temp.path}/secret.txt', target = '${temp.path}/written.txt';
      write(secret, 'private');
      for (final (name, program) in [('read', '($secret) (r) file pop'), ('write', '($target) (w) file closefile'), ('pipe', '(%pipe%echo) (r) file pop')]) {
        final file = '${temp.path}/$name.ps';
        write(file, '%!PS\n${program.replaceAll(r'\', '/')}\nshowpage\n');
        expect(() => convert(file, '${temp.path}/$name.pdf'), throwsA(isA<EngineException>()), reason: name);
      }
      expect(File(target).existsSync(), isFalse);
    });
  });
}
