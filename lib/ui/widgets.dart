import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../storage/database.dart';
import 'icons.dart';

/// Rubrium's mark for "you are here": a ribbon that hangs further down a cover
/// the further you have read, and marks saved pages in the reader.
class RibbonPainter extends CustomPainter {
  const RibbonPainter(this.color, {this.extent = 1});
  final Color color;
  final double extent;

  @override
  void paint(Canvas canvas, Size size) {
    final bottom = math.max(size.width * 1.2, size.height * extent);
    final notch = size.width * 0.5;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, bottom)
      ..lineTo(size.width / 2, bottom - notch)
      ..lineTo(0, bottom)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(RibbonPainter old) => old.color != color || old.extent != extent;
}

class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.book, required this.file, required this.width, this.showProgress = true, this.selected = false});

  final Book book;
  final File? file;
  final double width;
  final bool showProgress;
  final bool selected;

  static double heightFor(Book book, double width) => (width / book.coverAspect).clamp(width * 0.62, width * 1.62);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final height = heightFor(book, width);
    final pixels = (width * MediaQuery.devicePixelRatioOf(context)).round();
    final reading = showProgress && book.progress > 0 && book.finishedAt == null;
    return Container(
      width: width,
      height: height,
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        border: selected ? Border.all(color: c.accent, width: 3) : Border.all(color: c.ink.withValues(alpha: 0.12)),
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(2)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (file == null)
            Center(child: Glyph(RubriumIcon.lock, color: c.muted))
          else
            Image.file(
              file!,
              fit: BoxFit.cover,
              cacheWidth: pixels,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => Center(child: Glyph(RubriumIcon.pages, color: c.muted)),
            ),
          if (reading)
            Positioned(
              top: 0,
              bottom: 0,
              right: width * 0.1,
              width: math.max(6, width * 0.07),
              child: CustomPaint(painter: RibbonPainter(c.ribbon, extent: book.progress.clamp(0.06, 1))),
            ),
          if (selected)
            Align(
              alignment: Alignment.bottomRight,
              child: Container(
                color: c.accent,
                padding: const EdgeInsets.all(5),
                child: Glyph(RubriumIcon.check, size: 16, color: c.onAccent),
              ),
            ),
        ],
      ),
    );
  }
}

/// A quiet message for screens with nothing to show.
class EmptyMessage extends StatelessWidget {
  const EmptyMessage({super.key, required this.title, required this.body, this.action});
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Space.gutter, vertical: Space.xxl),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: context.type.headlineMedium),
          const SizedBox(height: Space.s),
          Text(body, style: context.type.bodyLarge?.copyWith(color: context.colors.muted)),
          if (action != null)
            Padding(
              padding: const EdgeInsets.only(top: Space.xl),
              child: action,
            ),
        ],
      ),
    ),
  );
}

/// Heading above a group of rows.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.padding = const EdgeInsets.fromLTRB(Space.gutter, Space.xl, Space.gutter, Space.s)});
  final String text;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Semantics(
      header: true,
      child: Text(text, style: context.type.titleSmall?.copyWith(color: context.colors.muted)),
    ),
  );
}

/// One choice out of a few, as plain text tabs with a rule under the selection.
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow({super.key, required this.options, required this.value, required this.onChanged, this.expand = true});
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final children = [
      for (final MapEntry(:key, value: label) in options.entries)
        Semantics(
          selected: key == value,
          button: true,
          child: InkWell(
            onTap: () => onChanged(key),
            child: AnimatedContainer(
              duration: Motion.quick,
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: Space.m),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: key == value ? c.accent : c.hairline, width: key == value ? 2 : 1),
                ),
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.labelLarge?.copyWith(color: key == value ? c.ink : c.muted),
              ),
            ),
          ),
        ),
    ];
    return Row(children: expand ? [for (final child in children) Expanded(child: child)] : children);
  }
}

Future<bool> confirm(BuildContext context, {required String title, required String body, required String action, bool destructive = false}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            style: destructive ? TextButton.styleFrom(foregroundColor: context.colors.ribbon) : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

/// Asks for one line of text. Returns null when dismissed.
Future<String?> askText(
  BuildContext context, {
  required String title,
  String initial = '',
  String? hint,
  String action = 'Save',
  bool obscure = false,
  String? error,
  int lines = 1,
}) => showDialog<String>(
  context: context,
  builder: (_) => _TextDialog(title: title, initial: initial, hint: hint, action: action, obscure: obscure, error: error, lines: lines),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.initial,
    required this.hint,
    required this.action,
    required this.obscure,
    required this.error,
    required this.lines,
  });
  final String title, initial, action;
  final String? hint, error;
  final bool obscure;
  final int lines;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 360,
      child: TextField(
        controller: _text,
        autofocus: true,
        obscureText: widget.obscure,
        minLines: widget.lines,
        maxLines: widget.lines == 1 ? 1 : 8,
        textCapitalization: widget.obscure ? TextCapitalization.none : TextCapitalization.sentences,
        decoration: InputDecoration(hintText: widget.hint, errorText: widget.error),
        onSubmitted: widget.lines == 1 ? (value) => Navigator.pop(context, value) : null,
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      TextButton(onPressed: () => Navigator.pop(context, _text.text), child: Text(widget.action)),
    ],
  );
}

void showMessage(BuildContext context, String text, {SnackBarAction? action}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        action: action,
        duration: Duration(seconds: action == null ? 4 : 8),
        // It must not cover the controls for good, but a screen reader needs time.
        persist: action != null && MediaQuery.accessibleNavigationOf(context),
      ),
    );
}

String fileSize(int bytes) {
  if (bytes < 1024 * 1024) return '${math.max(1, (bytes / 1024).round())} KB';
  final mb = bytes / (1024 * 1024);
  if (mb < 1024) return '${mb.toStringAsFixed(mb < 10 ? 1 : 0)} MB';
  return '${(mb / 1024).toStringAsFixed(1)} GB';
}

String duration(int seconds) {
  final minutes = (seconds / 60).round();
  if (minutes < 1) return 'under a minute';
  if (minutes < 60) return '$minutes min';
  return minutes % 60 == 0 ? '${minutes ~/ 60} h' : '${minutes ~/ 60} h ${minutes % 60} min';
}
