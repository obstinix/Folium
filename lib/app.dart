import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'convert/conversion_service.dart';
import 'convert/conversions_screen.dart';
import 'core/state.dart';
import 'core/theme.dart';
import 'journal/journal_screen.dart';
import 'library/library_screen.dart';
import 'ui/icons.dart';

class RubriumApp extends ConsumerWidget {
  const RubriumApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    title: 'Rubrium',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    themeMode: ref.watch(themeModeProvider),
    home: const HomeScreen(),
  );
}

/// Library, conversions and journal. A bar on phones, a rail on wide screens.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tab = 0;

  static const _tabs = [(RubriumIcon.library, 'Library'), (RubriumIcon.pages, 'Convert'), (RubriumIcon.journal, 'Journal')];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final converting = ref.watch(conversionQueueProvider.select((a) => a != null));
    Widget icon(int i) => Badge(isLabelVisible: i == 1 && converting, smallSize: 8, backgroundColor: c.accent, child: Glyph(_tabs[i].$1));
    final body = IndexedStack(
      index: _tab,
      children: [
        for (final (i, screen) in const [LibraryScreen(), ConversionsScreen(), JournalScreen()].indexed) TickerMode(enabled: i == _tab, child: screen),
      ],
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemBars(Theme.of(context).brightness),
      child: PopScope(
        canPop: _tab == 0,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) setState(() => _tab = 0);
        },
        child: Scaffold(
          body: wide
              ? Row(
                  children: [
                    DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        border: Border(right: BorderSide(color: c.hairline)),
                      ),
                      child: SafeArea(
                        right: false,
                        child: NavigationRail(
                          selectedIndex: _tab,
                          onDestinationSelected: (i) => setState(() => _tab = i),
                          labelType: NavigationRailLabelType.all,
                          destinations: [for (var i = 0; i < _tabs.length; i++) NavigationRailDestination(icon: icon(i), label: Text(_tabs[i].$2))],
                        ),
                      ),
                    ),
                    Expanded(child: body),
                  ],
                )
              : body,
          bottomNavigationBar: wide
              ? null
              : DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: c.hairline)),
                  ),
                  child: NavigationBar(
                    selectedIndex: _tab,
                    onDestinationSelected: (i) => setState(() => _tab = i),
                    destinations: [for (var i = 0; i < _tabs.length; i++) NavigationDestination(icon: icon(i), label: _tabs[i].$2)],
                  ),
                ),
        ),
      ),
    );
  }
}
