import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../storage/database.dart';
import '../ui/icons.dart';
import '../ui/widgets.dart';
import 'library_repository.dart';

Future<Shelf?> createShelf(BuildContext context, WidgetRef ref) async {
  String? error, name = '';
  while (true) {
    if (!context.mounted) return null;
    name = await askText(context, title: 'New shelf', hint: 'Name', action: 'Create', error: error, initial: name ?? '');
    if (name == null) return null;
    if (name.trim().isEmpty) {
      error = 'Give the shelf a name.';
      continue;
    }
    final shelf = await ref.read(libraryProvider).createShelf(name);
    if (shelf != null) return shelf;
    error = 'You already have a shelf with this name.';
  }
}

/// Puts [books] on shelves, or takes them off.
Future<void> showShelfPicker(BuildContext context, Set<String> books) =>
    showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => _ShelfPicker(books));

class _ShelfPicker extends ConsumerWidget {
  const _ShelfPicker(this.books);
  final Set<String> books;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shelves = ref.watch(shelvesProvider).value ?? const <Shelf>[];
    final entries = ref.watch(shelfEntriesProvider).value ?? const <ShelfEntry>[];
    return _SheetList(
      title: 'Put on shelf',
      children: [
        for (final shelf in shelves)
          Builder(
            builder: (context) {
              final on = entries.where((e) => e.shelf == shelf.id && books.contains(e.book)).length;
              return CheckboxListTile(
                title: Text(shelf.name),
                contentPadding: const EdgeInsets.symmetric(horizontal: Space.gutter),
                tristate: true,
                value: on == 0 ? false : (on == books.length ? true : null),
                onChanged: (_) => ref.read(libraryProvider).setOnShelf(shelf.id, books, on != books.length),
              );
            },
          ),
        ListTile(
          leading: Glyph(RubriumIcon.add, color: context.colors.accent),
          title: Text('New shelf', style: context.type.labelLarge?.copyWith(color: context.colors.accent)),
          onTap: () async {
            final shelf = await createShelf(context, ref);
            if (shelf != null) await ref.read(libraryProvider).setOnShelf(shelf.id, books, true);
          },
        ),
      ],
    );
  }
}

Future<void> showShelvesSheet(BuildContext context) =>
    showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => const _ShelfEditor());

class _ShelfEditor extends ConsumerWidget {
  const _ShelfEditor();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shelves = ref.watch(shelvesProvider).value ?? const <Shelf>[];
    final entries = ref.watch(shelfEntriesProvider).value ?? const <ShelfEntry>[];
    final library = ref.read(libraryProvider);
    return _SheetList(
      title: 'Shelves',
      children: [
        if (shelves.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.s),
            child: Text(
              'Shelves group books any way you like. A book can be on several at once.',
              style: context.type.bodyMedium?.copyWith(color: context.colors.muted),
            ),
          ),
        for (final shelf in shelves)
          ListTile(
            contentPadding: const EdgeInsets.only(left: Space.gutter, right: Space.s),
            title: Text(shelf.name),
            subtitle: Text(switch (entries.where((e) => e.shelf == shelf.id).length) {
              0 => 'Empty',
              1 => '1 book',
              final n => '$n books',
            }),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GlyphButton(
                  RubriumIcon.edit,
                  label: 'Rename ${shelf.name}',
                  onPressed: () async {
                    final name = await askText(context, title: 'Rename shelf', initial: shelf.name, action: 'Rename');
                    if (name == null || name.trim().isEmpty) return;
                    if (!await library.renameShelf(shelf.id, name) && context.mounted) showMessage(context, 'You already have a shelf called “${name.trim()}”');
                  },
                ),
                GlyphButton(
                  RubriumIcon.trash,
                  label: 'Delete ${shelf.name}',
                  onPressed: () async {
                    if (!await confirm(
                      context,
                      title: 'Delete “${shelf.name}”?',
                      body: 'The books on it stay in your library.',
                      action: 'Delete',
                      destructive: true,
                    )) {
                      return;
                    }
                    if (ref.read(libraryViewProvider).group == OnShelf(shelf.id)) ref.read(libraryViewProvider.notifier).show(const BuiltIn(BuiltInGroup.all));
                    await library.deleteShelf(shelf.id);
                  },
                ),
              ],
            ),
          ),
        ListTile(
          leading: Glyph(RubriumIcon.add, color: context.colors.accent),
          title: Text('New shelf', style: context.type.labelLarge?.copyWith(color: context.colors.accent)),
          onTap: () => createShelf(context, ref),
        ),
      ],
    );
  }
}

class _SheetList extends StatelessWidget {
  const _SheetList({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.m),
            child: Text(title, style: context.type.headlineSmall),
          ),
          ...children,
          const SizedBox(height: Space.s),
        ],
      ),
    ),
  );
}
