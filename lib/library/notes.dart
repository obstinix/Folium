import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../core/state.dart';
import '../core/theme.dart';
import '../reader/highlight.dart';
import '../reader/open_book.dart';
import '../storage/database.dart';
import '../ui/icons.dart';
import '../ui/widgets.dart';
import 'library_repository.dart';

/// A highlight, note or bookmark as a line in a list.
class MarkTile extends ConsumerWidget {
  const MarkTile({super.key, required this.mark, required this.onTap, this.place});
  final Mark mark;
  final VoidCallback onTap;

  /// Shown under the text, for example the chapter or the book's title.
  final String? place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bookmark = mark.color == null;
    final library = ref.read(libraryProvider);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.gutter, Space.m, Space.xs, Space.m),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 28,
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: bookmark
                      ? SizedBox(width: 10, height: 18, child: CustomPaint(painter: RibbonPainter(c.ribbon)))
                      : Container(width: 10, height: 18, color: HighlightColor.of(mark.color).on(dark: dark)),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mark.quote,
                    maxLines: bookmark ? 2 : 6,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.bodyLarge?.copyWith(height: 1.4, color: bookmark ? c.muted : null),
                  ),
                  if (mark.note.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: Space.s),
                      child: Text(mark.note, style: context.type.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                    ),
                  if (place ?? mark.chapterTitle case final text?)
                    Padding(
                      padding: const EdgeInsets.only(top: Space.xs),
                      child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodySmall),
                    ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'More',
              icon: Glyph(RubriumIcon.more, size: 20, color: c.muted),
              onSelected: (action) async {
                if (action == 'delete') return library.removeMark(mark.id);
                final note = await askText(context, title: 'Note', initial: mark.note, lines: 4);
                if (note != null) await library.editMark(mark.id, note: note.trim());
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'note', child: Text(mark.note.isEmpty ? 'Add note' : 'Edit note')),
                PopupMenuItem(value: 'delete', child: Text(bookmark ? 'Remove bookmark' : 'Remove highlight')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Notes and bookmarks of one book, in reading order.
class BookNotesScreen extends ConsumerWidget {
  const BookNotesScreen({super.key, required this.book});
  final Book book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marks = ref.watch(marksProvider(book.id)).value ?? const <Mark>[];
    return Scaffold(
      appBar: AppBar(
        leading: GlyphButton(RubriumIcon.back, label: 'Back', onPressed: () => Navigator.pop(context)),
        title: const Text('Notes and bookmarks'),
        actions: [
          if (marks.isNotEmpty)
            GlyphButton(RubriumIcon.share, label: 'Share notes', onPressed: () => shareNotes(ref, '${book.title} notes', notesAsMarkdown({book: marks}))),
          const SizedBox(width: Space.xs),
        ],
      ),
      body: marks.isEmpty
          ? const EmptyMessage(title: 'No notes here', body: 'Press and hold a word while reading to highlight it or write a note.')
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: Space.xxl),
              itemCount: marks.length,
              separatorBuilder: (_, _) => const Divider(indent: Space.gutter + 28),
              itemBuilder: (_, i) => MarkTile(
                mark: marks[i],
                onTap: () => openBook(context, book, at: marks[i]),
              ),
            ),
    );
  }
}

String notesAsMarkdown(Map<Book, List<Mark>> notes) {
  final out = StringBuffer();
  for (final MapEntry(key: book, value: marks) in notes.entries) {
    out.writeln('# ${book.title}');
    if (book.author != null) out.writeln('${book.author}');
    out.writeln();
    String? chapter;
    for (final mark in marks) {
      if (mark.chapterTitle != null && mark.chapterTitle != chapter) {
        chapter = mark.chapterTitle;
        out.writeln('## $chapter\n');
      }
      if (mark.color == null) {
        out.writeln('Bookmark: ${mark.quote}\n');
      } else {
        out.writeln('> ${mark.quote.replaceAll('\n', '\n> ')}\n');
      }
      if (mark.note.isNotEmpty) out.writeln('${mark.note}\n');
    }
  }
  return out.toString();
}

Future<void> shareNotes(WidgetRef ref, String name, String markdown) async {
  final safe = name.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), ' ').trim();
  final file = File(p.join(ref.read(libraryFilesProvider).scratch.path, 'notes.md'));
  await file.writeAsString(markdown, flush: true);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'text/markdown')],
      fileNameOverrides: ['$safe.md'],
    ),
  );
}
