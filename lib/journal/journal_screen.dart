import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../library/library_repository.dart';
import '../library/notes.dart';
import '../reader/open_book.dart';
import '../storage/database.dart';
import '../ui/icons.dart';
import '../ui/widgets.dart';
import 'reading_stats.dart';

/// Reading history on one side, every note on the other.
class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  bool _notes = false;

  @override
  Widget build(BuildContext context) {
    final books = {for (final b in ref.watch(booksProvider).value ?? const <Book>[]) b.id: b};
    final marks = (ref.watch(allMarksProvider).value ?? const <Mark>[]).where((m) => m.color != null).toList();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Space.gutter, Space.s, Space.s, Space.xs),
                child: SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(header: true, child: Text('Journal', style: context.type.headlineLarge)),
                      ),
                      if (_notes && marks.isNotEmpty)
                        GlyphButton(RubriumIcon.share, label: 'Share all notes', onPressed: () => shareNotes(ref, 'Rubrium notes', _allNotes(books, marks))),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
                child: ChoiceRow(options: const {false: 'Reading', true: 'Notes'}, value: _notes, onChanged: (v) => setState(() => _notes = v)),
              ),
            ),
            if (_notes) ..._noteSlivers(books, marks) else ..._historySlivers(books),
            const SliverToBoxAdapter(child: SizedBox(height: Space.xxl)),
          ],
        ),
      ),
    );
  }

  String _allNotes(Map<String, Book> books, List<Mark> marks) {
    final grouped = <Book, List<Mark>>{};
    for (final mark in marks) {
      if (books[mark.book] case final book?) (grouped[book] ??= []).add(mark);
    }
    for (final list in grouped.values) {
      list.sort((a, b) => a.section != b.section ? a.section - b.section : a.start - b.start);
    }
    return notesAsMarkdown(grouped);
  }

  List<Widget> _noteSlivers(Map<String, Book> books, List<Mark> marks) {
    if (marks.isEmpty) {
      return const [
        SliverToBoxAdapter(
          child: EmptyMessage(title: 'No notes yet', body: 'Press and hold a word while reading to highlight it or write a note. They all collect here.'),
        ),
      ];
    }
    return [
      SliverList.separated(
        itemCount: marks.length,
        separatorBuilder: (_, _) => const Divider(indent: Space.gutter + 28),
        itemBuilder: (_, i) {
          final book = books[marks[i].book];
          return MarkTile(
            mark: marks[i],
            place: book?.title,
            onTap: () {
              if (book != null) openBook(context, book, at: marks[i]);
            },
          );
        },
      ),
    ];
  }

  List<Widget> _historySlivers(Map<String, Book> books) {
    final sessions = ref.watch(sessionsProvider);
    if (sessions.isLoading) return const [];
    final stats = ReadingStats(sessions.value ?? const []);
    final finished = books.values.where((b) => b.finishedAt != null).length;
    if (stats.total == 0) {
      return const [
        SliverToBoxAdapter(
          child: EmptyMessage(title: 'Nothing read yet', body: 'Time spent in each book is kept here, on this device only.'),
        ),
      ];
    }
    final days = stats.days;
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.gutter, Space.xl, Space.gutter, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stats.weekTotal == 0 ? 'No reading in the last seven days' : '${duration(stats.weekTotal)} in the last seven days',
                style: context.type.headlineSmall,
              ),
              const SizedBox(height: Space.l),
              _Week(stats.week),
              const SizedBox(height: Space.m),
              Text(
                ['${duration(stats.total)} in all', if (finished > 0) '$finished ${finished == 1 ? 'book' : 'books'} finished'].join(', '),
                style: context.type.bodyMedium?.copyWith(color: context.colors.muted),
              ),
            ],
          ),
        ),
      ),
      SliverList.builder(
        itemCount: days.length,
        itemBuilder: (_, i) {
          final read = stats.byDayAndBook[days[i]]!.entries.toList()..sort((a, b) => b.value.$1 - a.value.$1);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionLabel(_dayName(days[i], stats.today)),
              for (final MapEntry(key: id, value: (seconds, pages)) in read)
                if (books[id] case final book?)
                  InkWell(
                    onTap: () => openBook(context, book),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Space.gutter, vertical: Space.s),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 36,
                            child: BookCover(book: book, file: ref.watch(libraryProvider).cover(book), width: 36, showProgress: false),
                          ),
                          const SizedBox(width: Space.l),
                          Expanded(
                            child: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.type.bodyLarge?.copyWith(height: 1.3)),
                          ),
                          const SizedBox(width: Space.m),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(duration(seconds), style: context.type.labelMedium),
                              if (pages > 0) Text('$pages ${pages == 1 ? 'page' : 'pages'}', style: context.type.labelSmall),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    ];
  }

  String _dayName(DateTime day, DateTime today) {
    if (day == today) return 'Today';
    if (day == DateTime(today.year, today.month, today.day - 1)) return 'Yesterday';
    return (day.year == today.year ? DateFormat.MMMMEEEEd() : DateFormat.yMMMMd()).format(day);
  }
}

/// Seven bars, one per day, with their times underneath.
class _Week extends StatelessWidget {
  const _Week(this.days);
  final List<(DateTime, int)> days;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final longest = math.max(1, days.map((d) => d.$2).reduce(math.max));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: Space.s,
      children: [
        for (final (day, seconds) in days)
          Expanded(
            child: Semantics(
              label: '${DateFormat.EEEE().format(day)}, ${seconds == 0 ? 'no reading' : duration(seconds)}',
              excludeSemantics: true,
              child: Column(
                children: [
                  Text(seconds == 0 ? '' : '${math.max(1, (seconds / 60).round())}', style: context.type.labelSmall),
                  const SizedBox(height: 4),
                  Container(height: seconds == 0 ? 2 : 8 + 72 * seconds / longest, color: seconds == 0 ? c.hairline : c.accent),
                  const SizedBox(height: 6),
                  Text(DateFormat.E().format(day), style: context.type.labelSmall),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
