import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../convert/convert_sheet.dart';
import '../core/format.dart';
import '../core/state.dart';
import '../core/theme.dart';
import '../files/importer.dart';
import '../reader/open_book.dart';
import '../settings/settings_screen.dart';
import '../storage/database.dart';
import '../ui/icons.dart';
import '../ui/widgets.dart';
import 'book_screen.dart';
import 'import_controller.dart';
import 'library_repository.dart';
import 'shelf_sheet.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _selected = <String>{};
  final _query = TextEditingController();
  bool _searching = false;
  StreamSubscription<ImportBatch>? _imports;

  @override
  void initState() {
    super.initState();
    final imports = ref.read(importControllerProvider.notifier);
    _imports = imports.results.listen(_onImported);
    if (ref.read(libraryRepairedProvider)) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => showMessage(context, 'Your library was damaged and has been repaired. Some notes or shelves may be missing.'),
      );
    }
    imports.takeReturningBooks();
    imports.takeLaunchFiles();
  }

  @override
  void dispose() {
    _imports?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onImported(ImportBatch batch) {
    if (!mounted) return;
    final results = batch.results;
    final failed = results.whereType<ImportFailed>().toList();
    final added = results.whereType<Imported>().toList();
    final owned = results.whereType<AlreadyOwned>().toList();
    if (results.length == 1 && failed.isEmpty) {
      final book = added.firstOrNull?.book ?? owned.first.book;
      // Someone who opens one file with Rubrium wants to read it.
      if (batch.sent) {
        openBook(context, book);
        return;
      }
      showMessage(
        context,
        added.isEmpty ? '“${book.title}” is already in your library' : 'Added “${book.title}”',
        action: SnackBarAction(label: 'Read', onPressed: () => openBook(context, book)),
      );
    } else if (failed.isEmpty) {
      showMessage(context, ['${added.length} added', if (owned.isNotEmpty) '${owned.length} already in your library'].join(', '));
    } else {
      showDialog<void>(
        context: context,
        builder: (_) => _ImportReport(added: added.length, owned: owned.length, failed: failed),
      );
    }
  }

  void _toggle(Book book) => setState(() => _selected.contains(book.id) ? _selected.remove(book.id) : _selected.add(book.id));

  void _tap(Book book) => _selected.isEmpty ? openBook(context, book) : _toggle(book);
  void _details(Book book) => _selected.isEmpty ? Navigator.push(context, MaterialPageRoute<void>(builder: (_) => BookScreen(id: book.id))) : _toggle(book);

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(booksProvider);
    final all = library.value ?? const <Book>[];
    _selected.removeWhere((id) => all.every((b) => b.id != id));
    final searching = _searching && _query.text.trim().isNotEmpty;
    final view = ref.watch(libraryViewProvider);
    final importing = ref.watch(importControllerProvider);
    final current = ([...all.where((b) => b.openedAt != null && b.finishedAt == null)]..sort((a, b) => b.openedAt!.compareTo(a.openedAt!))).firstOrNull;
    final showCurrent = !_searching && current != null && view.group == const BuiltIn(BuiltInGroup.all) && view.formats.isEmpty;
    // The current book already stands at the top; no need to show it twice.
    final books = searching
        ? searchBooks(all, _query.text)
        : ref.watch(visibleBooksProvider).where((b) => !showCurrent || view.sort != LibrarySort.opened || b.id != current.id).toList();

    return PopScope(
      canPop: _selected.isEmpty && !_searching && view.group == const BuiltIn(BuiltInGroup.all),
      onPopInvokedWithResult: (popped, _) {
        if (popped) return;
        setState(() {
          if (_selected.isNotEmpty) {
            _selected.clear();
          } else if (_searching) {
            _searching = false;
            _query.clear();
          } else {
            ref.read(libraryViewProvider.notifier).show(const BuiltIn(BuiltInGroup.all));
          }
        });
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              if (_selected.isNotEmpty) _selectionBar(all) else if (_searching) _searchBar() else _header(all.isNotEmpty),
              if (importing != null) _ImportStrip(importing),
              Expanded(
                child: library.isLoading && all.isEmpty
                    ? const SizedBox()
                    : CustomScrollView(
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        slivers: [
                          if (all.isEmpty)
                            SliverToBoxAdapter(
                              child: EmptyMessage(
                                title: 'Your library is empty',
                                body: 'Add books, comics and documents from this device. Rubrium keeps its own copy, so nothing is lost if the original moves.',
                                action: Wrap(
                                  spacing: Space.m,
                                  runSpacing: Space.m,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    FilledButton(
                                      onPressed: importing == null ? ref.read(importControllerProvider.notifier).pick : null,
                                      child: const Text('Add files'),
                                    ),
                                    Text(supportedFormatNames(), style: context.type.bodySmall),
                                  ],
                                ),
                              ),
                            )
                          else ...[
                            if (showCurrent)
                              SliverToBoxAdapter(
                                child: _CurrentBook(
                                  book: current,
                                  selecting: _selected.isNotEmpty,
                                  selected: _selected.contains(current.id),
                                  onTap: () => _tap(current),
                                  onLongPress: () => _toggle(current),
                                ),
                              ),
                            if (!_searching)
                              SliverToBoxAdapter(child: _Groups(onManage: (none) => none ? createShelf(context, ref) : showShelvesSheet(context))),
                            if (!_searching && books.isNotEmpty && view.formats.isNotEmpty) SliverToBoxAdapter(child: _FormatNotice(view.formats)),
                            if (books.isEmpty)
                              SliverToBoxAdapter(child: showCurrent ? null : _nothingHere(searching, view))
                            else if (view.asList)
                              SliverPadding(
                                padding: const EdgeInsets.only(top: Space.s),
                                sliver: SliverList.separated(
                                  itemCount: books.length,
                                  separatorBuilder: (_, _) => const Divider(indent: Space.gutter + 60),
                                  itemBuilder: (_, i) => _BookRow(
                                    book: books[i],
                                    selected: _selected.contains(books[i].id),
                                    onTap: () => _tap(books[i]),
                                    onLongPress: () => _toggle(books[i]),
                                    onDetails: _selected.isEmpty ? () => _details(books[i]) : null,
                                  ),
                                ),
                              )
                            else
                              _Shelves(books: books, selected: _selected, onTap: _tap, onDetails: _details, onLongPress: _toggle),
                            const SliverToBoxAdapter(child: SizedBox(height: Space.xxl)),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(bool hasBooks) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.gutter, Space.s, Space.s, Space.xs),
    child: Row(
      children: [
        Expanded(
          child: Semantics(header: true, child: Text('Library', style: context.type.headlineLarge)),
        ),
        if (hasBooks) ...[
          GlyphButton(RubriumIcon.search, label: 'Search library', onPressed: () => setState(() => _searching = true)),
          GlyphButton(
            RubriumIcon.view,
            label: 'Sort and filter',
            onPressed: () => showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => const _ViewSheet()),
          ),
        ],
        GlyphButton(
          RubriumIcon.settings,
          label: 'Settings',
          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
        ),
        GlyphButton(
          RubriumIcon.add,
          label: 'Add files',
          onPressed: ref.watch(importControllerProvider) == null ? ref.read(importControllerProvider.notifier).pick : null,
        ),
      ],
    ),
  );

  Widget _searchBar() => Padding(
    padding: const EdgeInsets.fromLTRB(Space.xs, Space.s, Space.gutter, Space.s),
    child: Row(
      children: [
        GlyphButton(
          RubriumIcon.back,
          label: 'Close search',
          onPressed: () => setState(() {
            _searching = false;
            _query.clear();
          }),
        ),
        Expanded(
          child: TextField(
            controller: _query,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(hintText: 'Title, author or file name'),
          ),
        ),
      ],
    ),
  );

  Widget _selectionBar(List<Book> all) {
    final books = all.where((b) => _selected.contains(b.id)).toList();
    final allFavourite = books.every((b) => b.favourite);
    final library = ref.read(libraryProvider);
    void done() => setState(_selected.clear);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.xs, Space.s, Space.s, Space.xs),
      child: Row(
        children: [
          GlyphButton(RubriumIcon.close, label: 'Clear selection', onPressed: done),
          Expanded(
            child: Text('${books.length} selected', style: context.type.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          GlyphButton(
            RubriumIcon.star,
            filled: allFavourite,
            label: allFavourite ? 'Remove from favourites' : 'Add to favourites',
            onPressed: () {
              library.setFavourite(books.map((b) => b.id), !allFavourite);
              done();
            },
          ),
          GlyphButton(
            RubriumIcon.shelf,
            label: 'Put on shelf',
            onPressed: () async {
              await showShelfPicker(context, books.map((b) => b.id).toSet());
              if (mounted) done();
            },
          ),
          GlyphButton(
            RubriumIcon.pages,
            label: 'Convert to PDF',
            onPressed: () async {
              if (await showConvertSheet(context, books) && mounted) done();
            },
          ),
          GlyphButton(
            RubriumIcon.trash,
            label: 'Remove',
            onPressed: () async {
              if (await confirmRemoval(context, books)) {
                await library.remove(books.map((b) => b.id).toList());
                if (mounted) done();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _nothingHere(bool searching, LibraryView view) {
    if (searching) return EmptyMessage(title: 'No matches', body: 'Nothing in your library matches “${_query.text.trim()}”.');
    if (view.formats.isNotEmpty) {
      return EmptyMessage(
        title: 'No matches',
        body: 'No books here in the formats you picked.',
        action: OutlinedButton(onPressed: ref.read(libraryViewProvider.notifier).clearFormats, child: const Text('Show all formats')),
      );
    }
    final (title, body) = switch (view.group) {
      BuiltIn(group: BuiltInGroup.reading) => ('Nothing in progress', 'Books you have started show up here until you finish them.'),
      BuiltIn(group: BuiltInGroup.unread) => ('All caught up', 'Every book here has been opened at least once.'),
      BuiltIn(group: BuiltInGroup.finished) => ('No finished books yet', 'A book moves here when you reach its last page.'),
      BuiltIn(group: BuiltInGroup.favourites) => ('No favourites yet', 'Press and hold a book, then choose the star.'),
      _ => ('This shelf is empty', 'Press and hold a book, then choose the shelf.'),
    };
    return EmptyMessage(title: title, body: body);
  }
}

String supportedFormatNames() => [for (final f in BookFormat.values) f.label].join(', ');

Future<bool> confirmRemoval(BuildContext context, List<Book> books) => confirm(
  context,
  title: books.length == 1 ? 'Remove this book?' : 'Remove ${books.length} books?',
  body:
      '${books.length == 1 ? '“${books.first.title}”' : 'They'} will be deleted from Rubrium along with any notes and reading history. Files elsewhere on your device stay where they are.',
  action: 'Remove',
  destructive: true,
);

String positionLabel(Book book) {
  if (book.finishedAt != null) return 'Finished';
  if (book.openedAt == null) return 'Not started';
  final percent = (book.progress * 100).round();
  if (!book.reflowable && book.pageCount != null) return 'Page ${book.section + 1} of ${book.pageCount}';
  return percent == 0 ? 'Just started' : '$percent% read';
}

class _CurrentBook extends ConsumerWidget {
  const _CurrentBook({required this.book, required this.selecting, required this.selected, required this.onTap, required this.onLongPress});
  final Book book;
  final bool selecting, selected;
  final VoidCallback onTap, onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    const height = 148.0;
    final width = math.min(height * book.coverAspect.clamp(0.62, 1.4), 170.0);
    return Semantics(
      button: true,
      selected: selecting ? selected : null,
      label: '${selecting ? '' : 'Continue reading '}${book.title}, ${positionLabel(book)}',
      excludeSemantics: true,
      onTap: onTap,
      onLongPress: onLongPress,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.gutter, Space.m, Space.gutter, Space.l),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              BookCover(book: book, file: ref.watch(libraryProvider).cover(book), width: width, selected: selected),
              const SizedBox(width: Space.l),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title, maxLines: 3, overflow: TextOverflow.ellipsis, style: context.type.headlineSmall),
                    if (book.author != null)
                      Padding(
                        padding: const EdgeInsets.only(top: Space.xs),
                        child: Text(
                          book.author!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.type.bodyMedium?.copyWith(color: c.muted),
                        ),
                      ),
                    const SizedBox(height: Space.m),
                    Text(positionLabel(book), style: context.type.labelMedium?.copyWith(color: c.ribbon)),
                    const SizedBox(height: Space.xs),
                    Text('Continue reading', style: context.type.labelLarge?.copyWith(color: c.accent)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// All, Reading, Unread ... followed by the reader's own shelves.
class _Groups extends ConsumerWidget {
  const _Groups({required this.onManage});
  final void Function(bool none) onManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final current = ref.watch(libraryViewProvider.select((v) => v.group));
    final shelves = ref.watch(shelvesProvider).value ?? const [];
    final groups = <(LibraryGroup, String)>[
      (const BuiltIn(BuiltInGroup.all), 'All'),
      (const BuiltIn(BuiltInGroup.reading), 'Reading'),
      (const BuiltIn(BuiltInGroup.unread), 'Unread'),
      (const BuiltIn(BuiltInGroup.finished), 'Finished'),
      (const BuiltIn(BuiltInGroup.favourites), 'Favourites'),
      for (final shelf in shelves) (OnShelf(shelf.id), shelf.name),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.hairline)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Space.m),
        child: Row(
          children: [
            for (final (group, label) in groups)
              Semantics(
                selected: group == current,
                button: true,
                child: Builder(
                  builder: (tab) => InkWell(
                    onTap: () {
                      ref.read(libraryViewProvider.notifier).show(group);
                      unawaited(Scrollable.ensureVisible(tab, alignment: 0.5, duration: Motion.quick, curve: Motion.curve));
                    },
                    child: Container(
                      height: 48,
                      alignment: Alignment.center,
                      margin: const EdgeInsets.symmetric(horizontal: Space.s),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(width: 2, color: group == current ? c.accent : Colors.transparent)),
                      ),
                      child: Text(label, style: context.type.labelLarge?.copyWith(color: group == current ? c.ink : c.muted)),
                    ),
                  ),
                ),
              ),
            TextButton(onPressed: () => onManage(shelves.isEmpty), child: Text(shelves.isEmpty ? 'New shelf' : 'Edit shelves')),
          ],
        ),
      ),
    );
  }
}

/// The grid. Covers keep their own proportions and stand on a common line, as
/// they would on a real shelf.
class _Shelves extends ConsumerWidget {
  const _Shelves({required this.books, required this.selected, required this.onTap, required this.onDetails, required this.onLongPress});
  final List<Book> books;
  final Set<String> selected;
  final ValueChanged<Book> onTap, onDetails, onLongPress;

  static const _gap = 18.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final available = constraints.crossAxisExtent - Space.gutter * 2;
      final columns = math.max(2, ((available + _gap) / (104 + _gap)).floor());
      final width = (available - _gap * (columns - 1)) / columns;
      final library = ref.watch(libraryProvider);
      final c = context.colors;
      return SliverList.builder(
        itemCount: (books.length / columns).ceil(),
        itemBuilder: (context, row) {
          final shelf = books.sublist(row * columns, math.min(books.length, (row + 1) * columns));
          Widget spread(List<Widget> children, CrossAxisAlignment align) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
            child: Row(crossAxisAlignment: align, spacing: _gap, children: children),
          );
          return Padding(
            padding: const EdgeInsets.only(top: Space.xl),
            child: Column(
              children: [
                spread([
                  for (final book in shelf)
                    Semantics(
                      button: true,
                      selected: selected.contains(book.id),
                      label: '${book.title}${book.author == null ? '' : ' by ${book.author}'}, ${positionLabel(book)}',
                      child: GestureDetector(
                        onTap: () => onTap(book),
                        onLongPress: () => onLongPress(book),
                        child: BookCover(book: book, file: library.cover(book), width: width, selected: selected.contains(book.id)),
                      ),
                    ),
                ], CrossAxisAlignment.end),
                Container(height: 1, color: c.hairline),
                spread([
                  for (final book in shelf)
                    SizedBox(
                      width: width,
                      child: Semantics(
                        button: true,
                        label: '${selected.isEmpty ? 'About ' : ''}${book.title}',
                        excludeSemantics: true,
                        onTap: () => onDetails(book),
                        onLongPress: () => onLongPress(book),
                        child: InkWell(
                          onTap: () => onDetails(book),
                          onLongPress: () => onLongPress(book),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 48),
                            padding: const EdgeInsets.only(top: Space.s, bottom: Space.xs),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.type.labelMedium?.copyWith(height: 1.25)),
                                const SizedBox(height: 2),
                                Text(
                                  book.author ?? BookFormat.byName(book.format)!.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.type.labelSmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ], CrossAxisAlignment.start),
              ],
            ),
          );
        },
      );
    },
  );
}

class _BookRow extends ConsumerWidget {
  const _BookRow({required this.book, required this.selected, required this.onTap, required this.onLongPress, required this.onDetails});
  final Book book;
  final bool selected;
  final VoidCallback onTap, onLongPress;
  final VoidCallback? onDetails;

  @override
  Widget build(BuildContext context, WidgetRef ref) => InkWell(
    onTap: onTap,
    onLongPress: onLongPress,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(Space.gutter, Space.m, Space.s, Space.m),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: BookCover(book: book, file: ref.watch(libraryProvider).cover(book), width: 44, showProgress: false, selected: selected),
          ),
          const SizedBox(width: Space.l),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.type.titleMedium?.copyWith(height: 1.25)),
                if (book.author != null)
                  Text(
                    book.author!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.bodyMedium?.copyWith(color: context.colors.muted),
                  ),
                const SizedBox(height: 2),
                Text('${BookFormat.byName(book.format)!.label}, ${positionLabel(book).toLowerCase()}', style: context.type.bodySmall),
              ],
            ),
          ),
          GlyphButton(RubriumIcon.info, label: 'About ${book.title}', color: context.colors.muted, onPressed: onDetails),
        ],
      ),
    ),
  );
}

class _ImportStrip extends StatelessWidget {
  const _ImportStrip(this.progress);
  final ImportProgress progress;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      children: [
        LinearProgressIndicator(
          minHeight: 2,
          value: progress.total == 1 ? null : progress.done / progress.total,
          backgroundColor: context.colors.hairline,
          color: context.colors.accent,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.gutter, vertical: Space.s),
          child: Row(
            children: [
              Expanded(
                child: Text('Adding ${progress.name}', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodySmall),
              ),
              if (progress.total > 1) Text('${progress.done + 1} of ${progress.total}', style: context.type.bodySmall),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Says that some books are hidden, and brings them back.
class _FormatNotice extends ConsumerWidget {
  const _FormatNotice(this.formats);
  final Set<String> formats;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.only(left: Space.gutter, right: Space.s, top: Space.xs),
    child: Row(
      children: [
        Expanded(
          child: Text(
            'Only ${[for (final f in BookFormat.values)
              if (formats.contains(f.name)) f.label].join(', ')}',
            style: context.type.bodySmall,
          ),
        ),
        TextButton(onPressed: ref.read(libraryViewProvider.notifier).clearFormats, child: const Text('Show all formats')),
      ],
    ),
  );
}

class _ImportReport extends StatelessWidget {
  const _ImportReport({required this.added, required this.owned, required this.failed});
  final int added, owned;
  final List<ImportFailed> failed;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(failed.length == 1 ? 'One file was not added' : '${failed.length} files were not added'),
    content: SizedBox(
      width: 420,
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final f in failed)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(f.name, style: context.type.titleSmall),
                  Text(f.failure.message, style: context.type.bodyMedium?.copyWith(color: context.colors.muted)),
                ],
              ),
            ),
          if (added + owned > 0)
            Text([if (added > 0) '$added added', if (owned > 0) '$owned already in your library'].join(', '), style: context.type.bodyMedium),
        ],
      ),
    ),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
  );
}

class _ViewSheet extends ConsumerWidget {
  const _ViewSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(libraryViewProvider);
    final change = ref.read(libraryViewProvider.notifier);
    final owned = {for (final b in ref.watch(booksProvider).value ?? const <Book>[]) b.format};
    final c = context.colors;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: Space.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
              child: ChoiceRow(options: const {false: 'Covers', true: 'List'}, value: view.asList, onChanged: change.showAsList),
            ),
            const SectionLabel('Sort by'),
            for (final sort in LibrarySort.values)
              ListTile(
                title: Text(sort.label),
                selected: view.sort == sort,
                visualDensity: VisualDensity.compact,
                trailing: view.sort == sort ? Glyph(RubriumIcon.check, color: c.accent) : null,
                onTap: () => change.sortBy(sort),
              ),
            if (owned.length > 1) ...[
              const SectionLabel('Only show'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
                child: Wrap(
                  spacing: Space.s,
                  runSpacing: Space.s,
                  children: [
                    for (final format in BookFormat.values.where((f) => owned.contains(f.name)))
                      FilterChip(
                        label: Text(format.label),
                        selected: view.formats.contains(format.name),
                        showCheckmark: false,
                        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6))),
                        side: BorderSide(color: view.formats.contains(format.name) ? c.accent : c.hairline),
                        backgroundColor: c.surface,
                        selectedColor: c.accent.withValues(alpha: 0.16),
                        labelStyle: context.type.labelMedium,
                        onSelected: (_) => change.toggleFormat(format.name),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
