import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../storage/database.dart';
import '../ui/icons.dart';
import 'highlight.dart';
import 'reader_controller.dart';
import 'speech.dart';

/// Page number and chapter in the bottom margin.
class PageFooter extends StatelessWidget {
  const PageFooter({super.key, required this.controller, required this.page, required this.bottom, required this.side});
  final ReaderController controller;
  final PageRef page;
  final double bottom, side;

  @override
  Widget build(BuildContext context) {
    final style = context.type.labelSmall;
    final number = controller.absolutePage(page);
    return ExcludeSemantics(
      child: Padding(
        padding: EdgeInsets.fromLTRB(side, 0, side, bottom + 12),
        child: Row(
          children: [
            Expanded(
              child: Text(controller.entryFor(page)?.title ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
            ),
            const SizedBox(width: Space.l),
            if (number != null) Text('${number + 1}', style: style?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
          ],
        ),
      ),
    );
  }
}

/// The bars above and below the page, shown by tapping its middle.
class ReaderControls extends StatefulWidget {
  const ReaderControls({
    super.key,
    required this.controller,
    required this.title,
    required this.shown,
    required this.bookmarked,
    required this.onClose,
    required this.onBookmark,
    required this.onSearch,
    required this.onContents,
    required this.onAppearance,
    required this.onListen,
  });
  final ReaderController controller;
  final String title;
  final bool shown, bookmarked;
  final VoidCallback onClose, onBookmark, onSearch, onContents, onAppearance;
  final VoidCallback? onListen;

  @override
  State<ReaderControls> createState() => _ReaderControlsState();
}

class _ReaderControlsState extends State<ReaderControls> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final book = widget.controller;
    final total = book.totalPages, here = book.absolutePage(book.current);
    final target = _dragging == null || total == null ? book.current : book.refOfAbsolute(_dragging!.round());
    final chapter = book.entryFor(target)?.title ?? widget.title;
    final page = _dragging?.round() ?? here;
    Widget slide({required bool top, required Widget child}) => Align(
      alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
      child: AnimatedSlide(
        offset: widget.shown ? Offset.zero : Offset(0, top ? -1 : 1),
        duration: Motion.settle,
        curve: Motion.curve,
        child: ExcludeFocus(
          excluding: !widget.shown,
          child: ExcludeSemantics(
            excluding: !widget.shown,
            child: IgnorePointer(
              ignoring: !widget.shown,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border(
                    top: top ? BorderSide.none : BorderSide(color: c.hairline),
                    bottom: top ? BorderSide(color: c.hairline) : BorderSide.none,
                  ),
                ),
                child: Material(type: MaterialType.transparency, child: child),
              ),
            ),
          ),
        ),
      ),
    );

    return Stack(
      children: [
        slide(
          top: true,
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 56,
              child: Row(
                children: [
                  const SizedBox(width: Space.xs),
                  GlyphButton(RubriumIcon.back, label: 'Back to library', onPressed: widget.onClose),
                  Expanded(
                    child: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.titleMedium),
                  ),
                  GlyphButton(RubriumIcon.search, label: 'Search this book', onPressed: widget.onSearch),
                  GlyphButton(
                    RubriumIcon.ribbon,
                    filled: widget.bookmarked,
                    color: widget.bookmarked ? c.ribbon : null,
                    label: widget.bookmarked ? 'Remove bookmark' : 'Bookmark this page',
                    onPressed: widget.onBookmark,
                  ),
                  const SizedBox(width: Space.xs),
                ],
              ),
            ),
          ),
        ),
        slide(
          top: false,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.gutter, Space.m, Space.gutter, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(chapter, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.labelMedium),
                      ),
                      const SizedBox(width: Space.l),
                      Text(
                        page == null || total == null ? '${(book.progress * 100).round()}%' : 'Page ${page + 1} of $total',
                        style: context.type.labelMedium?.copyWith(color: c.muted, fontFeatures: const [FontFeature.tabularFigures()]),
                      ),
                    ],
                  ),
                ),
                if (total != null && total > 1 && here != null)
                  Slider(
                    value: (_dragging ?? here.toDouble()).clamp(0, total - 1),
                    max: total - 1,
                    semanticFormatterCallback: (v) => 'Page ${v.round() + 1} of $total',
                    onChanged: (v) => setState(() => _dragging = v),
                    onChangeEnd: (v) async {
                      await book.goTo(book.refOfAbsolute(v.round()));
                      if (mounted) setState(() => _dragging = null);
                    },
                  )
                else
                  const SizedBox(height: 48),
                Row(
                  children: [
                    _action(RubriumIcon.contents, 'Contents', widget.onContents),
                    if (widget.onListen != null) _action(RubriumIcon.speaker, 'Listen', widget.onListen!),
                    _action(null, 'Appearance', widget.onAppearance),
                  ],
                ),
                const SizedBox(height: Space.xs),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _action(RubriumIcon? icon, String label, VoidCallback onTap) => Expanded(
    child: Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 26,
                child: icon == null ? Text('Aa', textScaler: TextScaler.noScaling, style: context.type.headlineSmall?.copyWith(height: 1.2)) : Glyph(icon),
              ),
              const SizedBox(height: 3),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.labelSmall),
            ],
          ),
        ),
      ),
    ),
  );
}

enum SelectionAction { highlight, note, copy, define, share, listen, remove }

/// What to do with selected text, or with a highlight that was tapped.
class SelectionBar extends StatelessWidget {
  const SelectionBar({super.key, required this.mark, required this.dark, required this.atTop, required this.onAction});
  final Mark? mark;
  final bool dark, atTop;
  final void Function(SelectionAction action, {String? color}) onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final existing = mark;
    Widget text(String label, SelectionAction action, {Color? color}) => TextButton(
      style: TextButton.styleFrom(
        foregroundColor: color ?? c.ink,
        padding: const EdgeInsets.symmetric(horizontal: Space.m),
      ),
      onPressed: () => onAction(action),
      child: Text(label),
    );
    return Align(
      alignment: atTop ? Alignment.topCenter : Alignment.bottomCenter,
      child: Material(
        color: c.surface,
        shape: Border(
          top: atTop ? BorderSide.none : BorderSide(color: c.hairline),
          bottom: atTop ? BorderSide(color: c.hairline) : BorderSide.none,
        ),
        child: SafeArea(
          top: atTop,
          bottom: !atTop,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.xs),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (existing != null && existing.note.isNotEmpty)
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxHeight: 160),
                    padding: const EdgeInsets.fromLTRB(Space.gutter, Space.m, Space.gutter, Space.xs),
                    child: SingleChildScrollView(child: Text(existing.note, style: context.type.bodyLarge)),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final color in HighlightColor.values)
                      Semantics(
                        button: true,
                        selected: existing?.color == color.name,
                        label: '${color.label} highlight',
                        child: InkResponse(
                          radius: 28,
                          onTap: () => onAction(SelectionAction.highlight, color: color.name),
                          child: SizedBox(
                            width: 60,
                            height: 48,
                            child: Center(
                              child: Container(
                                width: 34,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: color.on(dark: dark),
                                  border: Border.all(color: existing?.color == color.name ? c.ink : c.hairline, width: existing?.color == color.name ? 2 : 1),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      text(existing == null || existing.note.isEmpty ? 'Note' : 'Edit note', SelectionAction.note),
                      text('Copy', SelectionAction.copy),
                      if (existing == null) text('Define', SelectionAction.define),
                      text('Share', SelectionAction.share),
                      if (existing == null) text('Listen', SelectionAction.listen),
                      if (existing != null) text('Remove', SelectionAction.remove, color: c.ribbon),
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
}

/// Playback controls while the book is read aloud.
class SpeechBar extends StatelessWidget {
  const SpeechBar({super.key, required this.speech, required this.onRate});
  final SpeechController speech;
  final ValueChanged<double> onRate;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Material(
        color: c.surface,
        shape: Border(top: BorderSide(color: c.hairline)),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.s, vertical: Space.xs),
            // A slider takes all the height it is offered.
            child: SizedBox(
              height: 52,
              child: Row(
                children: [
                  GlyphButton(RubriumIcon.previous, label: 'Previous sentence', onPressed: () => speech.skip(-1)),
                  GlyphButton(
                    speech.playing ? RubriumIcon.pause : RubriumIcon.play,
                    label: speech.playing ? 'Pause' : 'Play',
                    onPressed: speech.playing ? speech.pause : speech.resume,
                  ),
                  GlyphButton(RubriumIcon.next, label: 'Next sentence', onPressed: () => speech.skip(1)),
                  Expanded(
                    child: Slider(
                      value: speech.rate,
                      min: 0.2,
                      divisions: 16,
                      semanticFormatterCallback: (v) => 'Speed ${(v * 2).toStringAsFixed(1)} times',
                      onChanged: onRate,
                    ),
                  ),
                  SizedBox(width: 38, child: Text('${(speech.rate * 2).toStringAsFixed(1)}×', style: context.type.labelMedium)),
                  GlyphButton(RubriumIcon.close, label: 'Stop listening', onPressed: speech.stop),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Offers the way back after following a link or jumping elsewhere.
class BackPill extends StatelessWidget {
  const BackPill({super.key, required this.onBack, required this.onDismiss});
  final VoidCallback onBack, onDismiss;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.ink,
      borderRadius: BorderRadius.circular(8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onBack,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Space.l, 9, Space.s, 9),
              child: Text('Back to where you were', style: context.type.labelLarge?.copyWith(color: c.ground)),
            ),
          ),
          Tooltip(
            message: 'Stay here',
            child: InkWell(
              onTap: onDismiss,
              child: SizedBox(
                width: 44,
                height: 38,
                child: Center(child: Glyph(RubriumIcon.close, size: 16, color: c.ground)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
