import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../storage/database.dart';
import '../ui/icons.dart';
import '../ui/widgets.dart';
import 'library_repository.dart';

/// Corrects what the file says about itself. The file is never modified.
class EditBookScreen extends ConsumerStatefulWidget {
  const EditBookScreen({super.key, required this.book});
  final Book book;

  @override
  ConsumerState<EditBookScreen> createState() => _EditBookScreenState();
}

class _EditBookScreenState extends ConsumerState<EditBookScreen> {
  late final _fields = {
    'Title': TextEditingController(text: widget.book.title),
    'Author': TextEditingController(text: widget.book.author),
    'Publisher': TextEditingController(text: widget.book.publisher),
    'Year published': TextEditingController(text: widget.book.published),
    'Language': TextEditingController(text: widget.book.language),
    'ISBN': TextEditingController(text: widget.book.isbn),
    'Description': TextEditingController(text: widget.book.description),
  };
  late final _before = _values();

  List<String> _values() => [for (final f in _fields.values) f.text];
  bool get _changed => _before.join('\u0000') != _values().join('\u0000');

  @override
  void dispose() {
    for (final f in _fields.values) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final v = _values();
    await ref
        .read(libraryProvider)
        .updateMetadata(widget.book.id, title: v[0], author: v[1], publisher: v[2], published: v[3], language: v[4], isbn: v[5], description: v[6]);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (popped, _) async {
      if (popped) return;
      if (!_changed ||
          await confirm(context, title: 'Discard changes?', body: 'Your edits to this book have not been saved.', action: 'Discard', destructive: true)) {
        if (context.mounted) Navigator.pop(context);
      }
    },
    child: Scaffold(
      appBar: AppBar(
        leading: GlyphButton(RubriumIcon.close, label: 'Cancel', onPressed: () => Navigator.maybePop(context)),
        title: const Text('Edit details'),
        actions: [
          TextButton(onPressed: _save, child: const Text('Save')),
          const SizedBox(width: Space.s),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Space.gutter, Space.s, Space.gutter, Space.xxl),
              children: [
                for (final MapEntry(key: label, value: controller) in _fields.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.l),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ExcludeSemantics(
                          child: Text(label, style: context.type.labelMedium?.copyWith(color: context.colors.muted)),
                        ),
                        const SizedBox(height: 6),
                        Semantics(
                          label: label,
                          child: TextField(
                            controller: controller,
                            style: context.type.bodyLarge,
                            minLines: label == 'Description' ? 4 : 1,
                            maxLines: label == 'Description' ? 10 : (label == 'Title' ? 3 : 1),
                            textCapitalization: label == 'Author' || label == 'Publisher' ? TextCapitalization.words : TextCapitalization.sentences,
                          ),
                        ),
                      ],
                    ),
                  ),
                Text('Changes apply to your library only. The file itself is left as it is.', style: context.type.bodySmall),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
