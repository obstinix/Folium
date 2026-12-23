// Two fingers on a page with a fixed layout: the page grows and no page turns.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rubrium/library/library_repository.dart';
import 'package:rubrium/reader/page_views.dart';
import 'package:rubrium/reader/page_widget.dart';
import 'package:rubrium/reader/reader_controller.dart';
import 'package:rubrium/reader/reading_style.dart';

import 'support/harness.dart';

const _screen = Size(360, 720);

void main() {
  for (final flow in PageFlow.values) {
    for (final (direction, step) in [('sideways', const Offset(4, 0)), ('up and down', const Offset(0, 4))]) {
      testWidgets('pinching $direction zooms, ${flow.name}', (tester) => tester.runAsync(() async {
            tester.view.physicalSize = _screen;
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final library = TestLibrary();
            await library.open();
            final repo = library.container.read(libraryProvider);
            final book = await library.bring('sample.cbz');
            final reader = ReaderController(book: book, library: repo, path: repo.readable(book).path, fontDirectory: library.files.fonts.path);
            await reader.open();
            final style = ReadingStyle(flow: flow);
            await reader.configure(style, _screen, style.layoutFor(_screen, top: 0, bottom: 0, sides: 0), 1);

            final turner = PageTurner();
            await tester.pumpWidget(Directionality(
              textDirection: TextDirection.ltr,
              child: MediaQuery(
                data: const MediaQueryData(size: _screen),
                child: ListenableBuilder(
                  listenable: reader,
                  builder: (_, _) => flow == PageFlow.paged
                      ? PagedView(controller: reader, marks: const [], turner: turner, insets: EdgeInsets.zero, footer: (_) => const SizedBox(), onTap: (_) {})
                      : ScrollingView(controller: reader, marks: const [], turner: turner, insets: EdgeInsets.zero, onTap: (_) {}),
                ),
              ),
            ));
            await tester.pump();

            final page = find.byWidgetPredicate((w) => w is ReaderPage && w.page == reader.current);
            final before = tester.getRect(page).width;
            final start = reader.current;
            const middle = Offset(180, 300);
            // One finger lands, and moves a little, before the other does.
            final one = await tester.startGesture(middle - step * 5, pointer: 1);
            await tester.pump(const Duration(milliseconds: 16));
            await one.moveBy(-step / 4);
            final two = await tester.startGesture(middle + step * 5, pointer: 2);
            for (var i = 0; i < 25; i++) {
              await one.moveBy(-step);
              await two.moveBy(step);
              await tester.pump(const Duration(milliseconds: 16));
            }
            await one.up();
            await two.up();
            for (var i = 0; i < 30; i++) {
              await tester.pump(const Duration(milliseconds: 16));
            }
            expect(reader.current, start);
            expect(tester.getRect(page).width, greaterThan(before * 2));

            await tester.pumpWidget(const SizedBox());
            await reader.close();
            await library.destroy();
          }), timeout: const Timeout(Duration(minutes: 1)));
    }
  }
}
