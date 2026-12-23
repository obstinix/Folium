// Turning pages with a screen reader, which scrolls through semantics instead of touching the page.
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rubrium/library/library_repository.dart';
import 'package:rubrium/reader/page_views.dart';
import 'package:rubrium/reader/reader_controller.dart';
import 'package:rubrium/reader/reading_style.dart';

import 'support/harness.dart';

const _screen = Size(360, 720);

void main() {
  for (final name in ['alice.epub', 'sample.cbz']) {
    testWidgets(
      'a screen reader turns one page at a time: $name',
      (tester) => tester.runAsync(() async {
        tester.view.physicalSize = _screen;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final semantics = tester.ensureSemantics();
        final focused = <int>[];
        tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, (message) async {
          final event = message! as Map<Object?, Object?>;
          if (event['type'] == 'focus') focused.add(event['nodeId']! as int);
          return null;
        });
        addTearDown(() => tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, null));

        final library = TestLibrary();
        await library.open();
        final repo = library.container.read(libraryProvider);
        final book = await library.bring(name);
        final reader = ReaderController(book: book, library: repo, path: repo.readable(book).path, fontDirectory: library.files.fonts.path);
        await reader.open();
        const style = ReadingStyle();
        await reader.configure(style, _screen, style.layoutFor(_screen, top: 0, bottom: 0, sides: 0), 1);
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(size: _screen, accessibleNavigation: true),
              child: ListenableBuilder(
                listenable: reader,
                builder: (_, _) => PagedView(
                  controller: reader,
                  marks: const [],
                  turner: PageTurner(),
                  insets: EdgeInsets.zero,
                  footer: (_) => const SizedBox(),
                  onTap: (_) {},
                ),
              ),
            ),
          ),
        );

        List<SemanticsNode> nodes(bool Function(SemanticsData data) test) {
          final found = <SemanticsNode>[];
          bool visit(SemanticsNode node) {
            if (test(node.getSemanticsData())) found.add(node);
            node.visitChildren(visit);
            return true;
          }

          tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!.visitChildren(visit);
          return found;
        }

        /// The pages that a screen reader finds.
        List<SemanticsNode> pages() => nodes((data) => data.hasAction(SemanticsAction.tap) && data.label.isNotEmpty);

        Future<void> frames(int count) async {
          for (var i = 0; i < count; i++) {
            await Future<void>.delayed(const Duration(milliseconds: 20));
            await tester.pump(const Duration(milliseconds: 16));
          }
        }

        await frames(20);
        for (final (action, step) in [(SemanticsAction.scrollLeft, 1), (SemanticsAction.scrollLeft, 1), (SemanticsAction.scrollRight, -1)]) {
          expect(pages(), hasLength(1), reason: 'the next page is not in sight yet');
          final before = reader.index;
          focused.clear();
          final owner = tester.binding.renderViews.single.owner!.semanticsOwner!;
          owner.performAction(nodes((data) => data.hasAction(action)).single.id, action);
          await frames(4);
          expect(reader.index, before + step);
          expect(pages(), hasLength(1), reason: 'the page is in place after a few frames');
          expect(focused, [pages().single.id], reason: 'reading goes on there');
          await frames(6);
          expect(reader.index, before + step);
        }

        semantics.dispose();
        await tester.pumpWidget(const SizedBox());
        await reader.close();
        await library.destroy();
      }),
      timeout: const Timeout(Duration(minutes: 1)),
    );
  }
}
