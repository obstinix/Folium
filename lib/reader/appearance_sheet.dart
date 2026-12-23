import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/state.dart';
import '../core/theme.dart';
import '../ui/icons.dart';
import '../ui/widgets.dart';
import 'reading_style.dart';

/// How the page looks. Changes show on the page behind the sheet at once.
Future<void> showAppearanceSheet(BuildContext context, {required bool reflowable, bool comic = false}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  barrierColor: Colors.transparent,
  backgroundColor: Colors.transparent,
  showDragHandle: false,
  builder: (_) => _AppearanceSheet(reflowable: reflowable, comic: comic),
);

class _AppearanceSheet extends ConsumerWidget {
  const _AppearanceSheet({required this.reflowable, required this.comic});
  final bool reflowable, comic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(readingStyleProvider);
    void change(ReadingStyle Function(ReadingStyle) edit) => ref.read(readingStyleProvider.notifier).update(edit);
    final c = pageColors(style.theme.paper, style.theme.ink, style.theme.second);
    // Follows the page colours as they are being chosen.
    return Theme(
      data: buildTheme(style.theme.isDark ? Brightness.dark : Brightness.light, c),
      child: Builder(
        builder: (context) => Material(
          color: c.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: c.hairline),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.56),
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.only(top: Space.gutter, bottom: MediaQuery.viewPaddingOf(context).bottom + Space.l),
              children: [
                if (!comic) ...[
                  _ThemeRow(style: style, onChanged: change),
                  const SizedBox(height: Space.m),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (reflowable) ...[
                        _Stepper(
                          label: 'Text size',
                          value: '${style.fontSize.round()}',
                          onLess: style.fontSize <= 11 ? null : () => change((s) => s.copyWith(fontSize: s.fontSize.roundToDouble() - 1)),
                          onMore: style.fontSize >= 40 ? null : () => change((s) => s.copyWith(fontSize: s.fontSize.roundToDouble() + 1)),
                        ),
                        _Stepper(
                          label: 'Line spacing',
                          value: style.lineHeight.toStringAsFixed(1),
                          onLess: style.lineHeight <= 1.15 ? null : () => change((s) => s.copyWith(lineHeight: _step(s.lineHeight, -0.1))),
                          onMore: style.lineHeight >= 2.35 ? null : () => change((s) => s.copyWith(lineHeight: _step(s.lineHeight, 0.1))),
                        ),
                        _Stepper(
                          label: 'Paragraph spacing',
                          value: style.paragraphSpacing.toStringAsFixed(1),
                          onLess: style.paragraphSpacing <= 0.05 ? null : () => change((s) => s.copyWith(paragraphSpacing: _step(s.paragraphSpacing, -0.2))),
                          onMore: style.paragraphSpacing >= 1.95 ? null : () => change((s) => s.copyWith(paragraphSpacing: _step(s.paragraphSpacing, 0.2))),
                        ),
                        _Stepper(
                          label: 'Margins',
                          value: '${style.margin.round()}',
                          onLess: style.margin <= 10 ? null : () => change((s) => s.copyWith(margin: s.margin - 4)),
                          onMore: style.margin >= 70 ? null : () => change((s) => s.copyWith(margin: s.margin + 4)),
                        ),
                        const SectionLabel(
                          'Font',
                          padding: EdgeInsets.only(top: Space.l, bottom: Space.xs),
                        ),
                        for (final font in BookFont.values)
                          Semantics(
                            button: true,
                            selected: style.font == font,
                            child: InkWell(
                              onTap: () => change((s) => s.copyWith(font: font)),
                              child: SizedBox(
                                height: 48,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        font.label,
                                        style: TextStyle(fontFamily: font.family, fontSize: 18, color: c.ink),
                                      ),
                                    ),
                                    if (style.font == font) Glyph(RubriumIcon.check, color: c.accent),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                      const SectionLabel('Page turning', padding: EdgeInsets.only(top: Space.l)),
                      ChoiceRow(
                        options: const {PageFlow.paged: 'Pages', PageFlow.scroll: 'Scrolling'},
                        value: style.flow,
                        onChanged: (v) => change((s) => s.copyWith(flow: v)),
                      ),
                      const SectionLabel('Brightness', padding: EdgeInsets.only(top: Space.l)),
                      Row(
                        children: [
                          Glyph(RubriumIcon.sun, size: 20, color: c.muted),
                          Expanded(
                            child: Slider(
                              value: style.brightness ?? 0.5,
                              min: 0.02,
                              label: 'Brightness',
                              onChanged: (v) => change((s) => s.copyWith(brightness: () => v)),
                            ),
                          ),
                          TextButton(
                            onPressed: style.brightness == null ? null : () => change((s) => s.copyWith(brightness: () => null)),
                            child: Text(style.brightness == null ? 'Automatic' : 'Reset'),
                          ),
                        ],
                      ),
                      if (reflowable) ...[
                        _Switch(
                          label: 'Justify text',
                          value: style.justify,
                          onChanged: (v) => change((s) => s.copyWith(justify: v)),
                        ),
                        _Switch(
                          label: 'Keep the publisher’s styling',
                          value: style.publisherStyles,
                          onChanged: (v) => change((s) => s.copyWith(publisherStyles: v)),
                        ),
                      ] else if (!comic)
                        _Switch(
                          label: 'Use page colours in documents',
                          value: style.tintDocuments,
                          onChanged: (v) => change((s) => s.copyWith(tintDocuments: v)),
                        ),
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

  static double _step(double value, double by) => double.parse((value + by).toStringAsFixed(1));
}

/// Every page colour in one row that slides sideways, from edge to edge.
class _ThemeRow extends StatefulWidget {
  const _ThemeRow({required this.style, required this.onChanged});
  final ReadingStyle style;
  final void Function(ReadingStyle Function(ReadingStyle)) onChanged;

  @override
  State<_ThemeRow> createState() => _ThemeRowState();
}

class _ThemeRowState extends State<_ThemeRow> {
  static const _width = 52.0;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _show(Duration.zero));
  }

  @override
  void didUpdateWidget(_ThemeRow old) {
    super.didUpdateWidget(old);
    if (old.style.theme.id != widget.style.theme.id) WidgetsBinding.instance.addPostFrameCallback((_) => _show(Motion.settle));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Brings the chosen colour to the middle, as far as the row allows.
  void _show(Duration duration) {
    if (!mounted || !_scroll.hasClients) return;
    final found = PageTheme.presets.indexWhere((t) => t.id == widget.style.theme.id);
    final index = found < 0 ? PageTheme.presets.length : found, position = _scroll.position;
    final target = (Space.gutter + index * (_width + Space.s) - (position.viewportDimension - _width) / 2).clamp(0.0, position.maxScrollExtent);
    if (duration == Duration.zero || MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(target, duration: duration, curve: Motion.curve);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors, style = widget.style, onChanged = widget.onChanged;
    final custom = PageTheme('custom', 'Custom', Color(style.customPaper), Color(style.customInk));
    Future<void> choose(PageTheme theme) async {
      if (theme.id == 'custom' && style.themeId == 'custom') {
        final chosen = await showDialog<PageTheme>(context: context, builder: (_) => _CustomColours(custom));
        if (chosen != null) onChanged((s) => s.copyWith(customPaper: chosen.paper.toARGB32(), customInk: chosen.ink.toARGB32()));
      } else {
        onChanged((s) => s.copyWith(themeId: theme.id));
      }
    }

    return SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
      child: Row(
        spacing: Space.s,
        children: [
          for (final theme in [...PageTheme.presets, custom])
            SizedBox(
              width: _width,
              child: Semantics(
                button: true,
                selected: style.themeId == theme.id,
                label: '${theme.name} page',
                excludeSemantics: true,
                onTap: () => choose(theme),
                child: InkWell(
                  onTap: () => choose(theme),
                  child: Column(
                    children: [
                      Container(
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: theme.paper,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: style.themeId == theme.id ? c.accent : c.hairline, width: style.themeId == theme.id ? 2.5 : 1),
                        ),
                        child: theme.id == 'custom' && style.themeId == 'custom'
                            ? Glyph(RubriumIcon.edit, size: 18, color: theme.ink)
                            : Text(
                                'Aa',
                                style: TextStyle(fontFamily: 'Literata', fontSize: 17, color: theme.second ?? theme.ink),
                              ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(theme.name, style: context.type.labelSmall?.copyWith(color: style.themeId == theme.id ? c.ink : c.muted)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CustomColours extends StatefulWidget {
  const _CustomColours(this.theme);
  final PageTheme theme;

  @override
  State<_CustomColours> createState() => _CustomColoursState();
}

class _CustomColoursState extends State<_CustomColours> {
  late HSLColor _paper = HSLColor.fromColor(widget.theme.paper), _ink = HSLColor.fromColor(widget.theme.ink);
  bool _editInk = false;

  /// Contrast ratio as defined by WCAG.
  double get _contrast {
    final a = _paper.toColor().computeLuminance() + 0.05, b = _ink.toColor().computeLuminance() + 0.05;
    return a > b ? a / b : b / a;
  }

  @override
  Widget build(BuildContext context) {
    final value = _editInk ? _ink : _paper;
    void set(HSLColor v) => setState(() => _editInk ? _ink = v : _paper = v);
    Widget slider(String label, double value, double max, ValueChanged<double> onChanged) => Row(
      children: [
        SizedBox(width: 84, child: Text(label, style: context.type.bodyMedium)),
        Expanded(
          child: Slider(value: value, max: max, onChanged: onChanged),
        ),
      ],
    );
    return AlertDialog(
      title: const Text('Custom page'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(Space.l),
                decoration: BoxDecoration(
                  color: _paper.toColor(),
                  border: Border.all(color: context.colors.hairline),
                ),
                child: Text(
                  'The quick brown fox jumps over the lazy dog.',
                  style: TextStyle(fontFamily: 'Literata', fontSize: 17, height: 1.45, color: _ink.toColor()),
                ),
              ),
              const SizedBox(height: Space.s),
              ChoiceRow(options: const {false: 'Paper', true: 'Text'}, value: _editInk, onChanged: (v) => setState(() => _editInk = v)),
              const SizedBox(height: Space.s),
              slider('Hue', value.hue, 360, (v) => set(value.withHue(v))),
              slider('Strength', value.saturation, 1, (v) => set(value.withSaturation(v))),
              slider('Lightness', value.lightness, 1, (v) => set(value.withLightness(v))),
              if (_contrast < 4.5)
                Text('These colours are close together and may be hard to read.', style: context.type.bodySmall?.copyWith(color: context.colors.ribbon)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(context, PageTheme('custom', 'Custom', _paper.toColor(), _ink.toColor())), child: const Text('Use')),
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.label, required this.value, required this.onLess, required this.onMore});
  final String label, value;
  final VoidCallback? onLess, onMore;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget button(String sign, String name, VoidCallback? onTap) => Semantics(
      button: true,
      enabled: onTap != null,
      label: name,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 48,
          child: Center(
            child: Text(
              sign,
              style: TextStyle(fontFamily: 'Atkinson', fontSize: 24, height: 1, color: onTap == null ? c.hairline : c.ink),
            ),
          ),
        ),
      ),
    );
    return Row(
      children: [
        Expanded(child: Text(label, style: context.type.bodyLarge)),
        button('−', 'Less ${label.toLowerCase()}', onLess),
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(36),
          child: Text(
            value,
            softWrap: false,
            textAlign: TextAlign.center,
            style: context.type.titleMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ),
        button('+', 'More ${label.toLowerCase()}', onMore),
      ],
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({required this.label, required this.value, required this.onChanged});
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label, style: context.type.bodyLarge),
    value: value,
    onChanged: onChanged,
  );
}
