import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rubrium_engine/rubrium_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../library/library_repository.dart';
import '../library/notes.dart';
import '../storage/database.dart';
import '../ui/widgets.dart';
import 'reader_controller.dart';

/// Table of contents and notes. Returns where to go, if anywhere.
Future<Object?> showContentsSheet(BuildContext context, ReaderController controller) => showModalBottomSheet<Object>(
  context: context,
  isScrollControlled: true,
  builder: (_) => _ContentsSheet(controller),
);

class _ContentsSheet extends ConsumerStatefulWidget {
  const _ContentsSheet(this.book);
  final ReaderController book;

  @override
  ConsumerState<_ContentsSheet> createState() => _ContentsSheetState();
}

class _ContentsSheetState extends ConsumerState<_ContentsSheet> {
  late bool _notes = widget.book.outline.isEmpty;
  late final _current = widget.book.entryFor(widget.book.current);
  static const _rowHeight = 52.0;
  late final _scroll = ScrollController(
    initialScrollOffset: _current == null ? 0 : ((widget.book.outline.indexOf(_current) - 3) * _rowHeight).clamp(0, double.infinity),
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final book = widget.book;
    final nested = book.outline.any((e) => e.level > 0);
    final marks = ref.watch(marksProvider(book.book.id)).value ?? const <Mark>[];
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.82,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
            child: ChoiceRow(
              options: {false: 'Contents', true: marks.isEmpty ? 'Notes' : 'Notes (${marks.length})'},
              value: _notes,
              onChanged: (v) => setState(() => _notes = v),
            ),
          ),
          Expanded(
            child: _notes
                ? marks.isEmpty
                      ? const Align(
                          alignment: Alignment.topLeft,
                          child: EmptyMessage(
                            title: 'No notes here',
                            body: 'Press and hold a word to highlight it or write a note. Bookmarks are listed here too.',
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.only(bottom: Space.xl),
                          itemCount: marks.length,
                          separatorBuilder: (_, _) => const Divider(indent: Space.gutter + 28),
                          itemBuilder: (_, i) => MarkTile(mark: marks[i], onTap: () => Navigator.pop(context, marks[i])),
                        )
                : book.outline.isEmpty
                ? const Align(
                    alignment: Alignment.topLeft,
                    child: EmptyMessage(title: 'No table of contents', body: 'This file does not include one. Use the slider or search to move around.'),
                  )
                : ListView.builder(
                    controller: _scroll,
                    itemExtent: _rowHeight,
                    padding: const EdgeInsets.only(bottom: Space.xl),
                    itemCount: book.outline.length,
                    itemBuilder: (_, i) {
                      final entry = book.outline[i];
                      final here = identical(entry, _current);
                      final page = entry.chapter < 0 ? null : book.absolutePage((chapter: entry.chapter, page: entry.page));
                      return InkWell(
                        onTap: entry.chapter < 0 ? null : () => Navigator.pop<OutlineEntry>(context, entry),
                        child: Container(
                          decoration: here
                              ? BoxDecoration(
                                  border: Border(left: BorderSide(color: c.ribbon, width: 4)),
                                )
                              : null,
                          padding: EdgeInsets.only(left: Space.gutter - (here ? 4 : 0) + 18.0 * entry.level.clamp(0, 4), right: Space.gutter),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  entry.title.isEmpty ? 'Untitled' : entry.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.type.bodyLarge?.copyWith(
                                    height: 1.25,
                                    fontWeight: here || (entry.level == 0 && nested) ? FontWeight.w600 : FontWeight.w400,
                                    color: here ? c.ink : null,
                                  ),
                                ),
                              ),
                              if (page != null)
                                Padding(
                                  padding: const EdgeInsets.only(left: Space.m),
                                  child: Text('${page + 1}', style: context.type.bodyMedium?.copyWith(color: c.muted)),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
