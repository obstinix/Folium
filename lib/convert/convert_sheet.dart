import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/state.dart';
import '../core/theme.dart';
import '../storage/database.dart';
import '../ui/icons.dart';
import '../ui/widgets.dart';
import 'conversion_service.dart';

/// Asks how to convert [books], then queues them. True if something was queued.
Future<bool> showConvertSheet(BuildContext context, List<Book> books) async {
  final convertible = books.where((b) => BookFormat.byName(b.format)?.convertsToPdf ?? false).toList();
  if (convertible.isEmpty) {
    showMessage(context, books.length == 1 ? 'This is already a PDF' : 'These are already PDFs');
    return false;
  }
  final queued =
      await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        builder: (_) => _ConvertSheet(convertible, skipped: books.length - convertible.length),
      ) ??
      false;
  if (queued && context.mounted) {
    showMessage(context, convertible.length == 1 ? 'Converting. You can keep reading.' : 'Converting ${convertible.length} books. You can keep reading.');
  }
  return queued;
}

class _ConvertSheet extends ConsumerStatefulWidget {
  const _ConvertSheet(this.books, {required this.skipped});
  final List<Book> books;
  final int skipped;

  @override
  ConsumerState<_ConvertSheet> createState() => _ConvertSheetState();
}

class _ConvertSheetState extends ConsumerState<_ConvertSheet> {
  ConversionOptions _options = const ConversionOptions();

  @override
  void initState() {
    super.initState();
    PreferenceStore.readAll(ref.read(databaseProvider)).then((saved) {
      if (mounted) setState(() => _options = ConversionOptions.decode(saved['conversion_options']));
    });
  }

  Future<void> _chooseFolder() async {
    try {
      final folder = await ref.read(platformFilesProvider).pickFolder();
      if (folder != null && mounted) setState(() => _options = _options.copyWith(folder: () => folder));
    } catch (_) {
      if (mounted) showMessage(context, 'That folder cannot be used');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final flows = widget.books.any((b) => b.reflowable);
    final folder = _options.folder;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Convert to PDF', style: context.type.headlineSmall),
            const SizedBox(height: Space.xs),
            Text(
              [
                widget.books.length == 1 ? widget.books.single.title : '${widget.books.length} books',
                if (widget.skipped > 0) '${widget.skipped} already PDF',
              ].join(', '),
              style: context.type.bodyMedium?.copyWith(color: c.muted),
            ),
            if (flows) ...[
              const SectionLabel('Page size', padding: EdgeInsets.only(top: Space.l)),
              ChoiceRow(
                options: {for (final s in PaperSize.values) s: s.label},
                value: _options.paper,
                onChanged: (v) => setState(() => _options = _options.copyWith(paper: v)),
              ),
              const SectionLabel('Text size', padding: EdgeInsets.only(top: Space.l)),
              ChoiceRow(
                options: {for (final s in PrintSize.values) s: s.label},
                value: _options.print,
                onChanged: (v) => setState(() => _options = _options.copyWith(print: v)),
              ),
            ] else
              Padding(
                padding: const EdgeInsets.only(top: Space.m),
                child: Text('Pages keep their original size.', style: context.type.bodyMedium),
              ),
            const SectionLabel(
              'Save a copy to',
              padding: EdgeInsets.only(top: Space.l, bottom: Space.xs),
            ),
            Row(
              children: [
                Glyph(RubriumIcon.folder, color: c.muted),
                const SizedBox(width: Space.m),
                Expanded(
                  child: Text(folder?.name ?? 'Rubrium only', style: context.type.bodyLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                if (folder != null)
                  TextButton(
                    onPressed: () => setState(() => _options = _options.copyWith(folder: () => null)),
                    child: const Text('Clear'),
                  ),
                TextButton(onPressed: _chooseFolder, child: Text(folder == null ? 'Choose folder' : 'Change')),
              ],
            ),
            const SizedBox(height: Space.l),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  ref.read(preferenceStoreProvider).write('conversion_options', _options.encode());
                  ref.read(conversionQueueProvider.notifier).enqueue(widget.books, _options);
                  Navigator.pop(context, true);
                },
                child: Text(widget.books.length == 1 ? 'Convert' : 'Convert ${widget.books.length} books'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
