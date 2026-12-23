import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:rubrium/reader/engine_tasks.dart';
import 'package:rubrium/reader/reading_style.dart';
import 'package:rubrium_engine/rubrium_engine.dart';

/// Books as they come, laid out with the app's own reading style.
void main() {
  late Directory temp;
  setUpAll(() {
    temp = Directory.systemTemp.createTempSync('rubrium_style');
    setEngineFontDirectory('assets/fonts');
  });
  tearDownAll(() => temp.deleteSync(recursive: true));

  T read<T>(String body, ReadingStyle style, T Function(EngineDocument doc) look) {
    final file = File('${temp.path}/book.xhtml')
      ..writeAsStringSync('<html xmlns="http://www.w3.org/1999/xhtml" xml:lang="en"><head><title>T</title></head><body>$body</body></html>');
    final doc = EngineDocument.open(file.path, 'xhtml')..layout(style.layoutFor(const Size(412, 860), top: 48, bottom: 48, sides: 0));
    try {
      return look(doc);
    } finally {
      doc.close();
    }
  }

  /// How far below "One" the line "Two" stands.
  double step(String body, ReadingStyle style) => read(body, style, (doc) {
    final text = doc.text(0, 0);
    return text.boxes[4 * text.codepoints.indexOf('T'.codeUnitAt(0)) + 1] - text.boxes[1];
  });

  test('the chosen space between paragraphs is what a plain book gets', () {
    double gap(double spacing) => step('<p>One</p><p>Two</p>', const ReadingStyle(fontSize: 20, lineHeight: 1.5).copyWith(paragraphSpacing: spacing));
    expect(gap(0), closeTo(30, 0.5));
    expect(gap(0.4), closeTo(38, 0.5));
    expect(gap(1.2), closeTo(54, 0.5));
    const asked = '<p style="margin-top:2em">Two</p>';
    expect(step('<p>One</p>$asked', const ReadingStyle(fontSize: 20, lineHeight: 1.5)), closeTo(70, 0.5), reason: 'the book asks for more');
  });

  test('an empty line between paragraphs does not become a hole', () {
    double gap(String between) => step('<p>One</p>$between<p>Two</p>', const ReadingStyle());
    final line = const ReadingStyle().fontSize * const ReadingStyle().lineHeight;
    expect(gap(''), lessThan(line * 1.5));
    expect(gap('<br/>'), greaterThan(line * 1.8));
    expect(gap('<br/>'), lessThan(line * 2.5));
  });

  test('words are split in justified text only, and never in lists', () {
    final words = 'Considerable understanding notwithstanding, extraordinary circumstances necessitate comprehensive investigations. ' * 5;
    int split(String body, ReadingStyle style) => read(body, style, (doc) => doc.text(0, 0).codepoints.where((c) => c == 0xAD).length);
    expect(split('<p>$words</p>', const ReadingStyle()), greaterThan(0));
    expect(split('<p>$words</p>', const ReadingStyle().copyWith(justify: false)), 0);
    expect(split('<ul><li>$words</li></ul>', const ReadingStyle()), 0);
  });

  test('a hyphen at the end of a line stays part of its word', () {
    final body = '<p>${'A well-read man remembers extraordinary conversations. ' * 10}</p>';
    read(body, const ReadingStyle(), (doc) {
      final text = doc.text(0, 0);
      final ends = [
        for (var i = 0; i < text.length; i++)
          if (text.endsLine(i)) text.codepoints[i],
      ];
      expect(ends, containsAll([0x2D, 0xAD]), reason: 'the example needs both kinds');
      final copied = text.substring(0, text.length);
      expect('well-read man'.allMatches(copied), hasLength(10));
      expect('extraordinary conversations'.allMatches(copied), hasLength(10));
      expect(searchPages(0, 0, 1, 'well-read', sectionIsPage: false)(doc), hasLength(10));
      expect(searchPages(0, 0, 1, 'extraordinary conversations', sectionIsPage: false)(doc), hasLength(10));
    });
  });

  test('a link keeps its colour in italics', () {
    int coloured(String body) => read(body, const ReadingStyle(), (doc) {
      final page = doc.render(0, 0, scale: 1, x: 0, y: 0, width: 412, height: 120).rgba;
      var count = 0;
      for (var at = 0; at < page.length; at += 4) {
        if (page[at] - page[at + 1] > 80) count++;
      }
      return count;
    });
    expect(coloured('<p><i>Notes</i></p>'), 0);
    expect(coloured('<p><a href="https://example.org"><i>Notes</i></a></p>'), greaterThan(20));
  });
}
