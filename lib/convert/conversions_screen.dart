import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../core/format.dart';
import '../core/state.dart';
import '../core/theme.dart';
import '../files/importer.dart';
import '../library/library_repository.dart';
import '../reader/open_book.dart';
import '../storage/database.dart';
import '../ui/icons.dart';
import '../ui/widgets.dart';
import 'conversion_service.dart';
import 'convert_sheet.dart';

enum _Action { save, share, retry, remove }

class ConversionsScreen extends ConsumerWidget {
  const ConversionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversions = ref.watch(conversionsProvider);
    final rows = conversions.value ?? const <Conversion>[];
    final hasSources = (ref.watch(booksProvider).value ?? const <Book>[]).any((b) => BookFormat.byName(b.format)!.convertsToPdf);
    void choose() => Navigator.push(context, MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => const ChooseBooksScreen()));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Space.gutter, Space.s, Space.s, Space.m),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(header: true, child: Text('Convert', style: context.type.headlineLarge)),
                    ),
                    if (rows.isNotEmpty && hasSources) TextButton(onPressed: choose, child: const Text('Choose books')),
                  ],
                ),
              ),
            ),
            if (rows.isEmpty && !conversions.isLoading)
              SliverToBoxAdapter(
                child: EmptyMessage(
                  title: 'Make a PDF of any book',
                  body: 'Conversion happens on this device and leaves the original as it is. Finished PDFs are listed here to open, save or share.',
                  action: hasSources
                      ? FilledButton(onPressed: choose, child: const Text('Choose books'))
                      : Text('Add a book to your library first.', style: context.type.bodyMedium),
                ),
              )
            else
              SliverList.separated(
                itemCount: rows.length,
                separatorBuilder: (_, _) => const Divider(indent: Space.gutter, endIndent: Space.gutter),
                itemBuilder: (_, i) => _ConversionRow(rows[i]),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: Space.xxl)),
          ],
        ),
      ),
    );
  }
}

class _ConversionRow extends ConsumerWidget {
  const _ConversionRow(this.job);
  final Conversion job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final queue = ref.read(conversionQueueProvider.notifier);
    final active = ref.watch(conversionQueueProvider.select((a) => a?.id == job.id ? a : null));
    final format = BookFormat.byName(job.format)?.label ?? job.format;
    final working = job.status == ConversionStatus.running || job.status == ConversionStatus.queued;
    final detail = switch (job.status) {
      ConversionStatus.queued => '$format, waiting',
      ConversionStatus.running =>
        active == null || active.total == 0
            ? '$format, preparing'
            : active.done == active.total
            ? 'Saving the PDF'
            : 'Page ${NumberFormat.decimalPattern().format(active.done)} of ${NumberFormat.decimalPattern().format(active.total)}',
      ConversionStatus.done => [
        'From $format',
        '${NumberFormat.decimalPattern().format(job.pages ?? 0)} ${job.pages == 1 ? 'page' : 'pages'}',
        fileSize(job.sizeBytes ?? 0),
        if (job.savedTo != null) 'saved to ${job.savedTo}',
      ].join(', '),
      ConversionStatus.failed => 'Not converted',
      ConversionStatus.cancelled => 'Cancelled',
      ConversionStatus.interrupted => 'Stopped when Rubrium closed',
    };
    return InkWell(
      onTap: job.status == ConversionStatus.done ? () => _open(context, ref) : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.gutter, Space.m, Space.xs, Space.m),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(job.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.type.titleMedium?.copyWith(height: 1.25)),
                  const SizedBox(height: 2),
                  Text(detail, style: context.type.bodySmall),
                  if (job.error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(job.error!, style: context.type.bodySmall?.copyWith(color: c.ribbon)),
                    ),
                  if (job.status == ConversionStatus.running)
                    Padding(
                      padding: const EdgeInsets.only(top: Space.s, right: Space.m),
                      child: LinearProgressIndicator(minHeight: 3, value: active?.fraction, color: c.accent, backgroundColor: c.hairline),
                    ),
                ],
              ),
            ),
            if (working)
              GlyphButton(RubriumIcon.close, label: 'Cancel conversion', onPressed: () => queue.cancel(job))
            else ...[
              if (job.status != ConversionStatus.done) TextButton(onPressed: () => queue.retry(job), child: const Text('Try again')),
              PopupMenuButton<_Action>(
                tooltip: 'More',
                icon: Glyph(RubriumIcon.more, color: c.muted),
                onSelected: (a) => _run(context, ref, a),
                itemBuilder: (_) => [
                  if (job.status == ConversionStatus.done) ...const [
                    PopupMenuItem(value: _Action.save, child: Text('Save a copy')),
                    PopupMenuItem(value: _Action.share, child: Text('Share')),
                    PopupMenuItem(value: _Action.retry, child: Text('Convert again')),
                  ],
                  PopupMenuItem(value: _Action.remove, child: Text(job.status == ConversionStatus.done ? 'Delete PDF' : 'Remove from list')),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Reading a converted PDF needs a place to keep notes and progress, so it
  /// joins the library the first time it is opened.
  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final file = ref.read(conversionQueueProvider.notifier).output(job);
    if (file == null) return;
    final result = await ref.read(importerProvider).import(file, name: pdfName(job.title));
    if (!context.mounted) return;
    switch (result) {
      case Imported(:final book) || AlreadyOwned(:final book):
        await openBook(context, book);
      case ImportFailed(:final failure):
        showMessage(context, failure.message);
    }
  }

  Future<void> _run(BuildContext context, WidgetRef ref, _Action action) async {
    final queue = ref.read(conversionQueueProvider.notifier);
    final file = queue.output(job), name = pdfName(job.title);
    switch (action) {
      case _Action.save:
        try {
          if (await ref.read(platformFilesProvider).saveAs(file!, name) && context.mounted) showMessage(context, 'Saved $name');
        } catch (_) {
          if (context.mounted) showMessage(context, 'The PDF could not be saved there');
        }
      case _Action.share:
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(file!.path, mimeType: 'application/pdf')],
            fileNameOverrides: [name],
          ),
        );
      case _Action.retry:
        final book = job.book == null ? null : await ref.read(libraryProvider).book(job.book!);
        if (!context.mounted) return;
        book == null ? showMessage(context, 'This book is no longer in your library') : await showConvertSheet(context, [book]);
      case _Action.remove:
        if (job.status == ConversionStatus.done &&
            !await confirm(
              context,
              title: 'Delete this PDF?',
              body: 'The book it came from stays in your library.${job.savedTo == null ? '' : ' The copy in ${job.savedTo} is kept.'}',
              action: 'Delete',
              destructive: true,
            )) {
          return;
        }
        await queue.remove(job);
    }
  }
}

/// Picks several books to convert in one go.
class ChooseBooksScreen extends ConsumerStatefulWidget {
  const ChooseBooksScreen({super.key});

  @override
  ConsumerState<ChooseBooksScreen> createState() => _ChooseBooksScreenState();
}

class _ChooseBooksScreenState extends ConsumerState<ChooseBooksScreen> {
  final _chosen = <String>{};

  @override
  Widget build(BuildContext context) {
    final books = (ref.watch(booksProvider).value ?? const <Book>[]).where((b) => BookFormat.byName(b.format)!.convertsToPdf).toList()
      ..sort((a, b) => a.sortTitle.compareTo(b.sortTitle));
    final all = _chosen.length == books.length;
    return Scaffold(
      appBar: AppBar(
        leading: GlyphButton(RubriumIcon.close, label: 'Close', onPressed: () => Navigator.pop(context)),
        title: const Text('Choose books'),
        actions: [
          TextButton(
            onPressed: () => setState(() => all ? _chosen.clear() : _chosen.addAll(books.map((b) => b.id))),
            child: Text(all ? 'Clear' : 'Select all'),
          ),
          const SizedBox(width: Space.s),
        ],
      ),
      body: ListView.builder(
        itemCount: books.length,
        itemBuilder: (_, i) {
          final book = books[i];
          return CheckboxListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: Space.gutter, vertical: 2),
            title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              [BookFormat.byName(book.format)!.label, if (book.author != null) book.author!].join(', '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            value: _chosen.contains(book.id),
            onChanged: (on) => setState(() => on! ? _chosen.add(book.id) : _chosen.remove(book.id)),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.gutter, Space.m, Space.gutter, Space.m),
          child: FilledButton(
            onPressed: _chosen.isEmpty
                ? null
                : () async {
                    if (await showConvertSheet(context, books.where((b) => _chosen.contains(b.id)).toList()) && context.mounted) Navigator.pop(context);
                  },
            child: Text(_chosen.length < 2 ? 'Continue' : 'Continue with ${_chosen.length} books'),
          ),
        ),
      ),
    );
  }
}
