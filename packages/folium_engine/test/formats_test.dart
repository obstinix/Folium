// Exercises every natively handled format against real documents.
// Extra samples are looked up in FOLIUM_SAMPLES; missing ones are skipped.
import 'dart:io';

import 'package:folium_engine/folium_engine.dart';
import 'package:test/test.dart';

final sources = '${Directory.current.path}/native/.sources';
final samples = Platform.environment['FOLIUM_SAMPLES'] ?? 'C:/dev/samples';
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
  setUpAll(() => temp = Directory.systemTemp.createTempSync('folium_engine'));
  tearDownAll(() => temp.deleteSync(recursive: true));

  test('EPUB', () => check('$samples/alice.epub', 'epub', minPages: 50, contains: 'Rabbit'));
  test('FB2 with Cyrillic', () => check('$samples/sample.fb2', 'fb2', minPages: 5, contains: 'Paragraph 3'));
  test('CBZ', () => check('$samples/sample.cbz', 'cbz', minPages: 12));
  test('XPS', () => check('$samples/sample.xps', 'xps', minPages: 3, contains: 'Folium XPS sample page 2'));
  test('OXPS', () => check('$samples/sample.oxps', 'oxps', minPages: 3, contains: 'Folium XPS sample page 2'));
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

  test('cancelling a conversion leaves no file', () {
    final doc = open('$samples/alice.epub', 'epub');
    addTearDown(doc.close);
    final progress = EngineProgress()..cancel();
    addTearDown(progress.dispose);
    final out = '${temp.path}/cancelled.pdf';
    expect(() => doc.convertToPdf(out, progress: progress), throwsA(isA<EngineException>().having((e) => e.failure, 'failure', EngineFailure.cancelled)));
    expect(File(out).existsSync(), isFalse);
  });
}
