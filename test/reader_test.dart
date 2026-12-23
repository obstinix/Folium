import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rubrium/core/failure.dart';
import 'package:rubrium/core/theme.dart';
import 'package:rubrium/library/library_repository.dart';
import 'package:rubrium/reader/engine_tasks.dart';
import 'package:rubrium/reader/highlight.dart';
import 'package:rubrium/reader/reader_controller.dart';
import 'package:rubrium/reader/reading_clock.dart';
import 'package:rubrium/reader/reading_style.dart';
import 'package:rubrium/reader/sentences.dart';
import 'package:rubrium/reader/speech.dart';
import 'package:rubrium/journal/reading_stats.dart';
import 'package:rubrium/storage/database.dart';

import 'support/harness.dart';

const screen = Size(360, 720);

/// Waits until [done] holds, checking on every change.
Future<void> until(ReaderController book, bool Function() done) async {
  if (done()) return;
  final ready = Completer<void>();
  void check() {
    if (done() && !ready.isCompleted) ready.complete();
  }

  book.addListener(check);
  await ready.future.timeout(const Duration(seconds: 40));
  book.removeListener(check);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('open book', () {
    late TestLibrary library;
    late LibraryRepository repo;
    setUp(() async {
      library = TestLibrary();
      await library.open();
      repo = library.container.read(libraryProvider);
    });
    tearDown(() => library.destroy());

    Future<ReaderController> open(Book book, {ReadingStyle style = const ReadingStyle(), String? password}) async {
      final reader = ReaderController(book: (await repo.book(book.id))!, library: repo, path: repo.readable(book).path, fontDirectory: library.files.fonts.path);
      await reader.open(password: password);
      await reader.configure(style, screen, style.layoutFor(screen, top: 40, bottom: 44, sides: 0), 1);
      return reader;
    }

    testWidgets('resumes at the same words after closing, resizing and restarting', (tester) => tester.runAsync(() async {
          final book = await library.bring('alice.epub');
          var reader = await open(book);
          await until(reader, () => reader.totalPages != null && reader.outline.isNotEmpty);
          final total = reader.totalPages!;
          expect(total, greaterThan(100));
          await reader.goTo(reader.refOfAbsolute(total ~/ 2));
          final info = (await reader.info(reader.current))!;
          final words = info.text.substring(0, 60);
          expect(words.trim(), isNotEmpty);
          await reader.close();

          await library.restart();
          repo = library.container.read(libraryProvider);
          final saved = (await repo.book(book.id))!;
          expect(saved.progress, closeTo(0.5, 0.02));
          expect(saved.openedAt, isNotNull);

          reader = await open(book);
          final again = (await reader.info(reader.current))!;
          expect(again.text.substring(0, 60), words);

          // Larger text: the same words must be on the page shown.
          const large = ReadingStyle(fontSize: 26);
          await reader.configure(large, screen, large.layoutFor(screen, top: 40, bottom: 44, sides: 0), 1);
          final offset = reader.place.offset;
          final bigger = (await reader.info(reader.current))!;
          expect(bigger.start, lessThanOrEqualTo(offset));
          expect(bigger.offsetAt(bigger.text.length), greaterThan(offset));
          await reader.close();
        }), timeout: const Timeout(Duration(minutes: 2)));

    testWidgets('walks from page to page across chapters without gaps', (tester) => tester.runAsync(() async {
          final reader = await open(await library.bring('alice.epub'));
          await until(reader, () => reader.totalPages != null);
          final seen = <PageRef>{};
          for (var i = reader.first; i <= reader.last; i++) {
            seen.add(reader.refAt(i)!);
          }
          expect(seen, hasLength(reader.totalPages!));
          expect(reader.refAt(reader.first - 1), isNull);
          expect(reader.refAt(reader.last + 1), isNull);
          for (final n in [0, 7, reader.totalPages! - 1]) {
            expect(reader.absolutePage(reader.refOfAbsolute(n)), n);
          }
          await reader.goTo(reader.refOfAbsolute(reader.totalPages! - 1));
          expect(reader.progress, 1);
          await reader.close();
          expect((await repo.watchBooks().first).single.finishedAt, isNotNull);
        }));

    testWidgets('goes back to where a jump began', (tester) => tester.runAsync(() async {
          final reader = await open(await library.bring('alice.epub'));
          await until(reader, () => reader.totalPages != null);
          await reader.goTo(reader.refOfAbsolute(20), remember: false);
          final before = reader.current;
          await reader.goTo(reader.refOfAbsolute(90));
          expect(reader.canGoBack, isTrue);
          await reader.goBack();
          expect(reader.current, before);
          expect(reader.canGoBack, isFalse);
          await reader.close();
        }));

    testWidgets('search finds text and lands on it', (tester) => tester.runAsync(() async {
          final reader = await open(await library.bring('alice.epub'));
          await until(reader, () => reader.totalPages != null);
          final hits = [for (final batch in await reader.search('MOCK  turtle').toList()) ...batch];
          expect(hits.length, greaterThan(40));
          final hit = hits[5];
          expect(hit.match.toLowerCase(), 'mock turtle');
          await reader.goToPlace((section: hit.section, offset: hit.start, pictures: 0));
          final info = (await reader.info(reader.current))!;
          final (from, to) = info.range(hit.start, hit.end)!;
          expect(info.text.substring(from, to).toLowerCase().replaceAll('\n', ' '), 'mock turtle');
          expect([for (final batch in await reader.search('zebra crossing').toList()) ...batch], isEmpty);
          await reader.close();
        }));

    testWidgets('highlights keep their words when the layout changes', (tester) => tester.runAsync(() async {
          final reader = await open(await library.bring('alice.epub'));
          final chapter = reader.current.chapter;
          final hits = [for (final batch in await reader.search('Curiouser and curiouser').toList()) ...batch];
          final hit = hits.first;
          expect(hit.section, isNot(chapter));
          for (final size in [14.0, 22.0]) {
            final style = ReadingStyle(fontSize: size, font: BookFont.atkinson);
            await reader.configure(style, screen, style.layoutFor(screen, top: 40, bottom: 44, sides: 0), 1);
            await reader.goToPlace((section: hit.section, offset: hit.start, pictures: 0));
            final info = (await reader.info(reader.current))!;
            final (from, _) = info.range(hit.start, hit.end)!;
            expect(info.text.substring(from, from + 9), 'Curiouser', reason: 'at size $size');
          }
          await reader.close();
        }));

    testWidgets('fixed pages open on the saved page and draw', (tester) => tester.runAsync(() async {
          final book = await library.bring('sample.cbr');
          await repo.savePosition(book.id, section: 3, offset: 0, progress: 0.4);
          final reader = await open(book);
          expect(reader.reflowable, isFalse);
          expect(reader.absolutePage(reader.current), 3);
          final image = (await reader.image(reader.current, 300, forEpoch: reader.epoch, isStale: () => false))!;
          expect(image.width, 300);
          image.dispose();
          await reader.close();
        }));

    testWidgets('a book reopens on the same page beside pictures without text', (tester) => tester.runAsync(() async {
          final book = await library.bring('sample.fb2');
          for (final page in [0, 1, 2]) {
            final reader = await open((await repo.book(book.id))!);
            await reader.goTo((chapter: 0, page: page));
            await reader.close();
            final again = await open((await repo.book(book.id))!);
            expect(again.current, (chapter: 0, page: page));
            await again.close();
          }
        }));

    testWidgets('links in the contents lead to the chapter heading', (tester) => tester.runAsync(() async {
          final reader = await open(await library.bring('moby.epub'));
          await until(reader, () => reader.totalPages != null);
          var checked = 0;
          for (var page = 0; page < 12; page++) {
            final info = (await reader.info((chapter: 1, page: page)))!;
            for (final link in info.links.where((l) => l.uri.isEmpty)) {
              final middle = Offset((link.left + link.right) / 2, (link.top + link.bottom) / 2);
              final at = [for (var i = 0; i < info.text.length; i++) if ((info.text.boxes[i * 4 + 1] + info.text.boxes[i * 4 + 3]) / 2 - middle.dy < 8 && middle.dy - (info.text.boxes[i * 4 + 1] + info.text.boxes[i * 4 + 3]) / 2 < 8) info.text.codepoints[i]];
              final number = RegExp(r'CHAPTER (\d+)').firstMatch(String.fromCharCodes(at))?.group(1);
              if (number == null) continue;
              await reader.followLink(link);
              final target = (await reader.info(reader.current))!;
              expect(target.text.substring(0, target.text.length), contains('CHAPTER $number.'));
              checked++;
            }
          }
          expect(checked, greaterThan(100));
          await reader.close();
        }), timeout: const Timeout(Duration(minutes: 2)));

    testWidgets('a layout replaced by a newer one never shows', (tester) => tester.runAsync(() async {
          final reader = await open(await library.bring('alice.epub'));
          Future<void> at(double size) {
            final style = ReadingStyle(fontSize: size);
            return reader.configure(style, screen, style.layoutFor(screen, top: 40, bottom: 44, sides: 0), 1);
          }

          await Future.wait([at(12), at(14), at(30)]);
          await until(reader, () => reader.totalPages != null);
          final large = reader.totalPages!;
          await at(12);
          await until(reader, () => reader.totalPages != null);
          expect(large, greaterThan(reader.totalPages! * 2));
          await reader.close();
        }));

    testWidgets('a second ink prints the headings and leaves the text alone', (tester) => tester.runAsync(() async {
          final book = await library.bring('alice.epub');
          for (final theme in [PageTheme.redInk, PageTheme.midnight, PageTheme.day]) {
            final reader = await open(book, style: ReadingStyle(themeId: theme.id));
            final image = (await reader.image((chapter: 4, page: 0), screen.width, forEpoch: reader.epoch, isStale: () => false))!;
            final pixels = (await image.toByteData())!;
            // The image has no more than a few hundred thousand pixels.
            int count(Color wanted) {
              final rgb = wanted.toARGB32() & 0xFFFFFF;
              var found = 0;
              for (var i = 0; i < pixels.lengthInBytes; i += 4) {
                if (pixels.getUint32(i) >> 8 == rgb) found++;
              }
              return found;
            }

            expect(count(theme.paper), greaterThan(image.width * image.height ~/ 2), reason: theme.name);
            expect(count(theme.ink), greaterThan(100), reason: theme.name);
            expect(count(theme.accent), theme.second == null ? 0 : greaterThan(100), reason: theme.name);
            image.dispose();
            await reader.close();
          }
        }));

    testWidgets('scrolled pages meet without a gap or an overlap', (tester) => tester.runAsync(() async {
          final book = await library.bring('alice.epub');
          for (final lineHeight in [1.2, 1.5, 2.0]) {
            final style = ReadingStyle(flow: PageFlow.scroll, lineHeight: lineHeight);
            final reader = ReaderController(book: book, library: repo, path: repo.readable(book).path, fontDirectory: library.files.fonts.path);
            await reader.open();
            await reader.configure(style, screen, style.layoutFor(screen, top: 0, bottom: 0, sides: 0), 1);
            await until(reader, () => reader.totalPages != null);
            const chapter = 4;
            double baseline(PageInfo info, int i) => info.text.boxes[i * 4 + 3];
            for (final page in [2, 3, 4]) {
              final ref = (chapter: chapter, page: page);
              (await reader.image(ref, screen.width, forEpoch: reader.epoch, isStale: () => false))!.dispose();
              final here = (await reader.info(ref))!, next = (await reader.info((chapter: chapter, page: page + 1)))!;
              final last = here.text.length - 1;
              final distance = reader.shownHeight(ref) - baseline(here, last) + baseline(next, 0);
              final pitch = lineHeight * style.fontSize;
              expect(distance, inInclusiveRange(pitch - 3, pitch + style.paragraphSpacing * style.fontSize + 3), reason: 'page $page at $lineHeight');
            }
            await reader.close();
          }
        }));

    testWidgets('reading aloud waits for the reader after the app was frozen', (tester) => tester.runAsync(() async {
          final spoken = <String>[];
          var said = Completer<int>();
          const channel = MethodChannel('flutter_tts');
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
            if (call.method != 'speak') return 1;
            spoken.add('${call.arguments is Map ? (call.arguments as Map)['text'] : call.arguments}');
            return (said = Completer<int>()).future;
          });
          addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
          Future<void> saying(int count) async {
            for (var i = 0; i < 200 && spoken.length < count; i++) {
              await Future<void>.delayed(const Duration(milliseconds: 10));
            }
            expect(spoken, hasLength(count));
          }

          final reader = await open(await library.bring('sample.epub'));
          var now = DateTime(2026, 1, 1, 20);
          final speech = SpeechController(reader, rate: 0.5, onSentence: () {}, now: () => now);
          await speech.start((chapter: 1, page: 0));
          await saying(1);
          now = now.add(const Duration(seconds: 6));
          said.complete(1);
          await saying(2);
          expect(speech.playing, isTrue);

          now = now.add(const Duration(hours: 3));
          said.complete(1);
          await Future<void>.delayed(const Duration(milliseconds: 100));
          expect(spoken, hasLength(2), reason: 'it must not go on by itself');
          expect((speech.active, speech.playing), (true, false));

          speech.resume();
          await saying(3);
          expect({...spoken}, hasLength(3), reason: 'it goes on with the next sentence');
          speech.dispose();
          await reader.close();
        }));

    testWidgets('locked PDFs ask for their password', (tester) => tester.runAsync(() async {
          final book = await library.bring('locked.pdf');
          expect(book.coverPath, isNull);
          final reader = ReaderController(book: book, library: repo, path: repo.readable(book).path, fontDirectory: library.files.fonts.path);
          await expectLater(reader.open(), throwsA(isA<Failure>().having((f) => f.needsPassword, 'needsPassword', isTrue)));
          reader.dispose();
          final right = await open(book, password: 'rubrium');
          expect(right.totalPages, 3);
          await right.close();
          expect((await repo.book(book.id))!.pageCount, 3);
        }));
  });

  group('sentences', () {
    late TestLibrary library;
    setUp(() async => (library = TestLibrary()).open());
    tearDown(() => library.destroy());

    testWidgets('cover a page in order without overlap', (tester) => tester.runAsync(() async {
          final book = await library.bring('alice.epub');
          final repo = library.container.read(libraryProvider);
          final reader = ReaderController(book: book, library: repo, path: repo.readable(book).path, fontDirectory: library.files.fonts.path);
          await reader.open();
          const style = ReadingStyle();
          await reader.configure(style, screen, style.layoutFor(screen, top: 40, bottom: 44, sides: 0), 1);
          await until(reader, () => reader.totalPages != null);
          final info = (await reader.info(reader.refOfAbsolute(reader.totalPages! ~/ 3)))!;
          final sentences = splitSentences(info.text);
          expect(sentences.length, greaterThan(2));
          var end = 0;
          for (final (from, to) in sentences) {
            expect(from, greaterThanOrEqualTo(end));
            expect(to, greaterThan(from));
            end = to;
          }
          await reader.close();
        }));
  });

  test('reading time stops counting when nothing happens', () {
    var now = DateTime(2026, 1, 1, 20);
    final clock = ReadingClock(now: () => now);
    now = now.add(const Duration(seconds: 50));
    clock.touch();
    now = now.add(const Duration(hours: 2));
    clock.touch();
    final session = clock.stop();
    expect(session.seconds, 50 + 180);
    now = now.add(const Duration(minutes: 5));
    clock.resume();
    now = now.add(const Duration(seconds: 20));
    expect(clock.stop().seconds, 20);
  });

  test('statistics add up by day and week', () {
    ReadingSession session(DateTime at, int seconds, [String book = 'a']) => ReadingSession(id: 0, book: book, startedAt: at, seconds: seconds, pages: 2);
    final now = DateTime(2026, 3, 10, 9);
    final stats = ReadingStats([session(DateTime(2026, 3, 10, 8), 60), session(DateTime(2026, 3, 10, 7), 30, 'b'), session(DateTime(2026, 3, 4, 8), 100), session(DateTime(2026, 3, 3, 8), 1000)], now: now);
    expect(stats.week.map((d) => d.$2), [100, 0, 0, 0, 0, 0, 90]);
    expect((stats.weekTotal, stats.total, stats.pagesTurned), (190, 1190, 8));
    expect(stats.days.first, DateTime(2026, 3, 10));
    expect(stats.byDayAndBook[DateTime(2026, 3, 10)], {'a': (60, 2), 'b': (30, 2)});
  });

  test('reading style survives storage and bad data', () {
    const style = ReadingStyle(themeId: 'sepia', font: BookFont.vollkorn, fontSize: 21, flow: PageFlow.scroll, brightness: 0.3, justify: false);
    final back = ReadingStyle.decode(style.encode());
    expect(back.encode(), style.encode());
    expect(ReadingStyle.decode('nonsense').encode(), const ReadingStyle().encode());
    expect(ReadingStyle.decode('{"size": 900, "font": "gone"}').fontSize, 40);
  });

  double contrast(Color a, Color b) {
    final x = a.computeLuminance() + 0.05, y = b.computeLuminance() + 0.05;
    return x > y ? x / y : y / x;
  }

  test('the interface is easy to read', () {
    for (final c in [RubriumColors.light, RubriumColors.dark]) {
      for (final ground in [c.ground, c.surface]) {
        expect(contrast(c.ink, ground), greaterThanOrEqualTo(7));
        for (final color in [c.muted, c.accent, c.ribbon]) {
          expect(contrast(color, ground), greaterThanOrEqualTo(4.5));
        }
      }
      expect(contrast(c.onAccent, c.accent), greaterThanOrEqualTo(4.5));
    }
  });

  group('page colours', () {

    Color marked(Color paper, Color mark, {required bool dark}) {
      double blend(double p, double m) => dark ? p + m - p * m : p * m;
      return Color.from(alpha: 1, red: blend(paper.r, mark.r), green: blend(paper.g, mark.g), blue: blend(paper.b, mark.b));
    }

    test('have names of their own and survive storage', () {
      expect({for (final t in PageTheme.presets) t.id}, hasLength(PageTheme.presets.length));
      expect({for (final t in PageTheme.presets) t.name}, hasLength(PageTheme.presets.length));
      for (final t in PageTheme.presets) {
        expect(ReadingStyle.decode(ReadingStyle(themeId: t.id).encode()).theme, same(t));
      }
    });

    for (final t in PageTheme.presets) {
      test('${t.name} is easy to read', () {
        final c = pageColors(t.paper, t.ink, t.second);
        expect(contrast(t.ink, t.paper), greaterThanOrEqualTo(7));
        expect(contrast(t.accent, t.paper), greaterThanOrEqualTo(4.5));
        expect(contrast(c.accent, c.onAccent), greaterThanOrEqualTo(4.5));
        expect(contrast(c.muted, t.paper), greaterThanOrEqualTo(4.5));
        expect(contrast(c.ribbon, t.paper), greaterThanOrEqualTo(3));
        for (final mark in HighlightColor.values) {
          final under = marked(t.paper, mark.on(dark: t.isDark), dark: t.isDark);
          // The marker lies over the letters too.
          final letters = marked(t.ink, mark.on(dark: t.isDark), dark: t.isDark);
          expect(contrast(letters, under), greaterThanOrEqualTo(4.5), reason: mark.label);
          final apart = (under.r - t.paper.r).abs() + (under.g - t.paper.g).abs() + (under.b - t.paper.b).abs();
          expect(apart, greaterThan(0.2), reason: '${mark.label} must show on the paper');
        }
      });
    }
  });

  test('queries are folded like the text they are compared with', () => expect(foldQuery('  Brontë’s   Émile '), "bronte's emile"));
}
