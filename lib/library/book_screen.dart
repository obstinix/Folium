import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../convert/convert_sheet.dart';
import '../core/format.dart';
import '../core/state.dart';
import '../core/theme.dart';
import '../reader/open_book.dart';
import '../storage/database.dart';
import '../ui/icons.dart';
import '../ui/widgets.dart';
import 'edit_book_screen.dart';
import 'library_repository.dart';
import 'library_screen.dart';
import 'notes.dart';
import 'shelf_sheet.dart';

enum _Action { edit, finished, share, export, remove }

/// Everything about one book.
class BookScreen extends ConsumerWidget {
  const BookScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(bookProvider(id)).value;
    if (book == null) return Scaffold(appBar: AppBar());
    final library = ref.watch(libraryProvider);
    final c = context.colors;
    final format = BookFormat.byName(book.format)!;
    final shelves = ref.watch(shelvesProvider).value ?? const <Shelf>[];
    final onShelves = {
      for (final e in ref.watch(shelfEntriesProvider).value ?? const <ShelfEntry>[])
        if (e.book == id) e.shelf,
    };
    final marks = ref.watch(marksProvider(id)).value ?? const <Mark>[];
    final seconds = (ref.watch(sessionsProvider).value ?? const <ReadingSession>[]).where((s) => s.book == id).fold(0, (sum, s) => sum + s.seconds);
    final date = DateFormat.yMMMMd();
    final facts = <(String, String)>[
      ('Format', format.label),
      ('Size', fileSize(book.sizeBytes)),
      if (book.pageCount != null) ('Pages', NumberFormat.decimalPattern().format(book.pageCount)),
      if (book.publisher != null) ('Publisher', book.publisher!),
      if (book.published != null) ('Published', book.published!),
      if (book.language != null) ('Language', _language(book.language!)),
      if (book.isbn != null) ('ISBN', book.isbn!),
      ('File', book.fileName),
      ('Added', date.format(book.addedAt)),
      if (book.finishedAt != null) ('Finished', date.format(book.finishedAt!)),
      if (seconds > 0) ('Time reading', duration(seconds)),
    ];

    final coverWidth = math.min(132.0, 190 * book.coverAspect);
    return Scaffold(
      appBar: AppBar(
        leading: GlyphButton(RubriumIcon.back, label: 'Back', onPressed: () => Navigator.pop(context)),
        actions: [
          GlyphButton(
            RubriumIcon.star,
            filled: book.favourite,
            label: book.favourite ? 'Remove from favourites' : 'Add to favourites',
            color: book.favourite ? c.accent : null,
            onPressed: () => library.setFavourite([id], !book.favourite),
          ),
          PopupMenuButton<_Action>(
            tooltip: 'More',
            icon: const Glyph(RubriumIcon.more),
            onSelected: (action) => _run(context, ref, book, action),
            itemBuilder: (_) => [
              const PopupMenuItem(value: _Action.edit, child: Text('Edit details')),
              PopupMenuItem(value: _Action.finished, child: Text(book.finishedAt == null ? 'Mark as finished' : 'Start over')),
              const PopupMenuItem(value: _Action.share, child: Text('Share file')),
              const PopupMenuItem(value: _Action.export, child: Text('Save a copy')),
              const PopupMenuItem(value: _Action.remove, child: Text('Remove from library')),
            ],
          ),
          const SizedBox(width: Space.xs),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.only(top: Space.s, bottom: Space.xxl),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BookCover(book: book, file: library.cover(book), width: coverWidth),
                      const SizedBox(width: Space.gutter),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(book.title, style: context.type.headlineMedium, maxLines: 5, overflow: TextOverflow.ellipsis),
                            if (book.author != null)
                              Padding(
                                padding: const EdgeInsets.only(top: Space.s),
                                child: Text(book.author!, style: context.type.bodyLarge),
                              ),
                            const SizedBox(height: Space.s),
                            Text(
                              positionLabel(book),
                              style: context.type.labelMedium?.copyWith(color: book.openedAt != null && book.finishedAt == null ? c.ribbon : c.muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.gutter, Space.xl, Space.gutter, Space.s),
                  child: Row(
                    spacing: Space.m,
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () => openBook(context, book),
                          child: Text(book.openedAt == null || book.finishedAt != null ? 'Read' : 'Continue'),
                        ),
                      ),
                      if (format.convertsToPdf)
                        Expanded(
                          child: OutlinedButton(onPressed: () => showConvertSheet(context, [book]), child: const Text('Convert to PDF')),
                        ),
                    ],
                  ),
                ),
                if (book.description != null)
                  Padding(padding: const EdgeInsets.fromLTRB(Space.gutter, Space.l, Space.gutter, 0), child: _Description(book.description!)),
                const SizedBox(height: Space.l),
                const Divider(),
                _LinkRow(
                  label: 'Shelves',
                  value: onShelves.isEmpty ? 'None' : shelves.where((s) => onShelves.contains(s.id)).map((s) => s.name).join(', '),
                  onTap: () => showShelfPicker(context, {id}),
                ),
                const Divider(),
                _LinkRow(
                  label: 'Notes and bookmarks',
                  value: marks.isEmpty ? 'None' : '${marks.length}',
                  onTap: marks.isEmpty ? null : () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => BookNotesScreen(book: book))),
                ),
                const Divider(),
                const SizedBox(height: Space.s),
                for (final (label, value) in facts)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.gutter, vertical: 7),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 116,
                          child: Text(label, style: context.type.bodyMedium?.copyWith(color: c.muted)),
                        ),
                        Expanded(child: SelectableText(value, style: context.type.bodyMedium)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _run(BuildContext context, WidgetRef ref, Book book, _Action action) async {
    final library = ref.read(libraryProvider);
    switch (action) {
      case _Action.edit:
        await Navigator.push(context, MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => EditBookScreen(book: book)));
      case _Action.finished:
        await library.setFinished(book.id, book.finishedAt == null);
      case _Action.share:
        await SharePlus.instance.share(ShareParams(files: [XFile(library.original(book).path)], fileNameOverrides: [book.fileName]));
      case _Action.export:
        try {
          final saved = await ref.read(platformFilesProvider).saveAs(library.original(book), book.fileName);
          if (saved && context.mounted) showMessage(context, 'Saved ${book.fileName}');
        } catch (_) {
          if (context.mounted) showMessage(context, 'The copy could not be saved');
        }
      case _Action.remove:
        if (!await confirmRemoval(context, [book])) return;
        if (context.mounted) Navigator.pop(context);
        await library.remove([book.id]);
    }
  }
}

const _languages = {
  'en': 'English',
  'fr': 'French',
  'de': 'German',
  'es': 'Spanish',
  'it': 'Italian',
  'pt': 'Portuguese',
  'ru': 'Russian',
  'nl': 'Dutch',
  'pl': 'Polish',
  'sv': 'Swedish',
  'da': 'Danish',
  'no': 'Norwegian',
  'fi': 'Finnish',
  'ja': 'Japanese',
  'zh': 'Chinese',
  'ko': 'Korean',
  'ar': 'Arabic',
  'hi': 'Hindi',
  'el': 'Greek',
  'la': 'Latin',
  'cs': 'Czech',
  'hu': 'Hungarian',
  'tr': 'Turkish',
  'uk': 'Ukrainian',
  'bn': 'Bengali',
  'ta': 'Tamil',
  'he': 'Hebrew',
};
String _language(String code) => _languages[code.toLowerCase().split(RegExp('[-_]')).first] ?? code;

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.label, required this.value, required this.onTap});
  final String label, value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
        child: Row(
          children: [
            // The value moves below the label when large text leaves no room.
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.s),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: Space.l,
                  children: [
                    Text(label, style: context.type.titleMedium),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.bodyMedium?.copyWith(color: context.colors.muted),
                    ),
                  ],
                ),
              ),
            ),
            if (onTap != null)
              Padding(
                padding: const EdgeInsets.only(left: Space.s),
                child: Glyph(RubriumIcon.forward, size: 18, color: context.colors.muted),
              ),
          ],
        ),
      ),
    ),
  );
}

class _Description extends StatefulWidget {
  const _Description(this.text);
  final String text;

  @override
  State<_Description> createState() => _DescriptionState();
}

class _DescriptionState extends State<_Description> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => setState(() => _open = !_open),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.text, maxLines: _open ? null : 4, overflow: _open ? null : TextOverflow.ellipsis, style: context.type.bodyLarge),
        if (widget.text.length > 180)
          Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: Text(_open ? 'Less' : 'More', style: context.type.labelLarge?.copyWith(color: context.colors.accent)),
          ),
      ],
    ),
  );
}
