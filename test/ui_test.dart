import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show LicenseRegistry;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rubrium/app.dart';
import 'package:rubrium/convert/convert_sheet.dart';
import 'package:rubrium/core/state.dart';
import 'package:rubrium/library/book_screen.dart';
import 'package:rubrium/library/edit_book_screen.dart';
import 'package:rubrium/reader/appearance_sheet.dart';
import 'package:rubrium/reader/reading_style.dart';
import 'package:rubrium/settings/settings_screen.dart';
import 'package:rubrium/storage/database.dart';
import 'package:rubrium/ui/icons.dart';
import 'package:rubrium/ui/widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

/// Screens at the sizes people use. A widget that runs out of room throws in a
/// test, so building each screen is itself the check.
const _screens = {
  'phone': (Size(412, 915), 1.0),
  'small phone, large text': (Size(320, 568), 2.0),
  'phone on its side': (Size(800, 360), 1.0),
  'tablet': (Size(1280, 800), 1.3),
};

void main() {
  setUpAll(() async {
    for (final (family, prefix) in const [('Atkinson', 'Atkinson'), ('Literata', 'Literata'), ('LiterataDisplay', 'LiterataDisplay')]) {
      final loader = FontLoader(family);
      for (final file in Directory('assets/fonts').listSync().whereType<File>().where((f) => f.uri.pathSegments.last.startsWith('$prefix-'))) {
        loader.addFont(file.readAsBytes().then(ByteData.sublistView));
      }
      await loader.load();
    }
  });

  test('every icon draws inside its grid', () {
    for (final icon in RubriumIcon.values) {
      final bounds = icon.path.getBounds();
      expect(bounds.isEmpty && !icon.dots, isFalse, reason: icon.name);
      expect(const Rect.fromLTRB(-0.5, -0.5, 24.5, 24.5).expandToInclude(bounds), const Rect.fromLTRB(-0.5, -0.5, 24.5, 24.5), reason: icon.name);
    }
  });

  test('the version is read from pubspec.yaml', () {
    expect(versionIn('name: a\nversion: 1.2.3+45\nflutter:\n  version: 9'), '1.2.3');
    expect(versionIn('version: 2.0.0-beta.1\r\n'), '2.0.0-beta.1');
    expect(versionIn(File('pubspec.yaml').readAsStringSync()), matches(r'^\d+\.\d+\.\d+'));
  });

  test('app and engine are built with the same NDK', () {
    final app = RegExp('ndkVersion = "([^"]+)"').firstMatch(File('android/app/build.gradle.kts').readAsStringSync())!.group(1);
    final engine = RegExp("_ndkVersion = '([^']+)'").firstMatch(File('packages/rubrium_engine/hook/build.dart').readAsStringSync())!.group(1);
    expect(engine, app);
  });

  testWidgets('every library and font comes with its licence', (tester) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerLicences();
    final names = <String>{};
    await tester.runAsync(() async {
      await for (final entry in LicenseRegistry.licenses) {
        names.addAll(entry.packages);
      }
    });
    expect(
      names,
      containsAll([
        'Rubrium',
        'MuPDF',
        'DjVuLibre',
        'libmobi',
        'libarchive',
        'Ghostscript',
        'AndroidX, Kotlin and other Android libraries',
        'Atkinson Hyperlegible Next',
        'Literata',
        'Vollkorn',
        'OpenDyslexic',
      ]),
    );
  });

  testWidgets('a message with a button leaves by itself, unless a screen reader is on', (tester) async {
    for (final reader in [false, true]) {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(accessibleNavigation: reader),
          child: MaterialApp(
            home: Scaffold(key: ValueKey(reader), body: const SizedBox()),
          ),
        ),
      );
      showMessage(
        tester.element(find.byType(SizedBox).first),
        'Added',
        action: SnackBarAction(label: 'Read', onPressed: () {}),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Added'), findsOneWidget);
      await tester.pump(const Duration(seconds: 9));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Added'), reader ? findsOneWidget : findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  for (final MapEntry(key: name, value: (size, scale)) in _screens.entries) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'screens fit: $name, ${brightness.name}',
        (tester) => tester.runAsync(() async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          tester.platformDispatcher.platformBrightnessTestValue = brightness;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);

          final library = TestLibrary();
          await library.open();
          final long = fakeBook(
            'The Life and Strange Surprizing Adventures of Robinson Crusoe, of York, Mariner',
            author: 'Daniel Defoe and a Great Many Other Contributors',
            opened: DateTime(2026, 5),
            progress: 0.4,
          );
          final books = [
            long,
            fakeBook('Emma', author: 'Jane Austen', favourite: true),
            fakeBook('Beowulf', format: 'pdf', opened: DateTime(2026, 4), finished: DateTime(2026, 6), progress: 1),
          ];

          Future<void> settle() async {
            for (var i = 0; i < 4; i++) {
              await Future<void>.delayed(const Duration(milliseconds: 20));
              await tester.pump(const Duration(milliseconds: 200));
            }
          }

          // What a screen reader and unsteady fingers need, wherever the test has been.
          final semantics = tester.ensureSemantics();
          final problems = <String>{};
          Future<void> usable(String where) async {
            for (final guideline in [androidTapTargetGuideline, labeledTapTargetGuideline]) {
              final result = await guideline.evaluate(tester);
              if (!result.passed) problems.add('$where: ${result.reason}');
            }
            // A button that swallows the tap of its child can be read, but not pressed.
            bool visit(SemanticsNode node) {
              final data = node.getSemanticsData(), flags = data.flagsCollection;
              if (flags.isButton && flags.isEnabled != Tristate.isFalse && !data.hasAction(SemanticsAction.tap)) {
                problems.add('$where: "${data.label}" cannot be pressed');
              }
              node.visitChildren(visit);
              return true;
            }

            tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!.visitChildren(visit);
          }

          /// Lists are only laid out as far as they are seen.
          Future<void> toEnd() async {
            final list = find.byWidgetPredicate((w) => w is ScrollView && w.scrollDirection == Axis.vertical).hitTestable();
            for (var i = 0; i < 6 && list.evaluate().isNotEmpty; i++) {
              await tester.drag(list.last, const Offset(0, -300), warnIfMissed: false);
              await tester.pump(const Duration(milliseconds: 100));
            }
            await settle();
          }

          await tester.pumpWidget(UncontrolledProviderScope(container: library.container, child: const RubriumApp()));
          await settle();
          expect(find.text('Your library is empty'), findsOneWidget);
          await usable('Empty library');

          for (final book in books) {
            await library.db.into(library.db.books).insert(book.toCompanion(false));
          }
          await library.db
              .into(library.db.marks)
              .insert(
                MarksCompanion.insert(
                  book: long.id,
                  section: 0,
                  start: 10,
                  end: 40,
                  color: const Value('straw'),
                  quote: 'My father, a wise and grave man, gave me serious and excellent counsel',
                  note: const Value('Compare chapter two'),
                  createdAt: DateTime(2026, 5, 2),
                ),
              );
          await settle();
          expect(find.text(long.title), findsWidgets);
          await usable('Library');
          await toEnd();
          await usable('Library, end');
          expect(find.text('Emma'), findsWidgets);

          for (final tab in ['Convert', 'Journal', 'Library']) {
            await tester.tap(find.text(tab).last);
            await settle();
            await usable(tab);
          }
          final context = tester.element(find.byType(HomeScreen));
          for (final screen in <Widget>[BookScreen(id: long.id), EditBookScreen(book: long), const SettingsScreen()]) {
            Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen)).ignore();
            await settle();
            expect(find.byWidget(screen), findsOneWidget);
            await usable('${screen.runtimeType}');
            await toEnd();
            await usable('${screen.runtimeType}, end');
            if (screen is SettingsScreen) expect(find.text('Rubrium ${versionIn(File('pubspec.yaml').readAsStringSync())}'), findsOneWidget);
            Navigator.pop(context);
            await settle();
          }
          showConvertSheet(context, [books[1]]).ignore();
          await settle();
          expect(find.text('Page size'), findsOneWidget);
          await usable('Convert sheet');
          Navigator.pop(context);
          await settle();

          // The chosen page colour is in sight, however far along the row it is.
          ReadingStyle style() => library.container.read(readingStyleProvider);
          for (final theme in [PageTheme.madder, PageTheme.day, PageTheme.redInk]) {
            library.container.read(readingStyleProvider.notifier).update((s) => s.copyWith(themeId: theme.id));
            showAppearanceSheet(context, reflowable: true).ignore();
            await settle();
            expect(find.text(theme.name).hitTestable(), findsOneWidget);
            final next = PageTheme.presets[(PageTheme.presets.indexOf(theme) + 1) % PageTheme.presets.length];
            await tester.ensureVisible(find.text(next.name));
            await tester.tap(find.text(next.name));
            await settle();
            expect(style().themeId, next.id);
            expect(find.text(next.name).hitTestable(), findsOneWidget);
            await settle(); // While the row of colours moves, nothing in it can be pressed.
            await usable('Appearance');
            Navigator.pop(context);
            await settle();
          }

          await tester.pumpWidget(const SizedBox());
          semantics.dispose();
          await library.destroy();
          expect(problems, isEmpty);
        }),
        timeout: const Timeout(Duration(minutes: 1)),
      );
    }
  }
}
