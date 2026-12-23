import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:rubrium_engine/rubrium_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/database.dart';
import 'engine_tasks.dart';
import 'highlight.dart';
import 'reader_controller.dart';

/// What was under the finger.
class PageTap {
  const PageTap(this.ref, this.global, {this.link, this.mark});
  final PageRef ref;
  final Offset global;
  final PageLink? link;
  final Mark? mark;
}

/// One page: its image, with marks, selection and links on top.
class ReaderPage extends StatefulWidget {
  const ReaderPage({
    super.key,
    required this.controller,
    required this.page,
    required this.width,
    required this.marks,
    required this.onTap,
    this.visible = true,
    this.oneAtATime = false,
    this.zoom,
  });

  final ReaderController controller;
  final PageRef page;
  final double width;
  final List<Mark> marks;
  final ValueChanged<PageTap> onTap;
  final bool visible;

  /// Whether this page replaces another when it becomes [visible]. A screen
  /// reader then goes on reading here.
  final bool oneAtATime;

  /// Magnification applied around this page, used to redraw it sharply.
  final ValueNotifier<PageZoom>? zoom;

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

/// The visible part of a page, in the page widget's own coordinates.
class PageZoom {
  const PageZoom(this.scale, this.visible);
  static const none = PageZoom(1, Rect.zero);
  final double scale;
  final Rect visible;
}

class _ReaderPageState extends State<ReaderPage> {
  ui.Image? _image;
  ui.Image? _detail;
  Rect _detailRect = Rect.zero;
  PageInfo? _info;
  late int _epoch = widget.controller.epoch;
  int _detailRequest = 0;
  bool _failed = false;
  final _words = GlobalKey();

  ReaderController get _book => widget.controller;
  double get _scale => widget.width / _book.pageSize(widget.page).width;

  @override
  void initState() {
    super.initState();
    _image = _book.cachedImage(widget.page, widget.width);
    _info = _book.infoNow(widget.page);
    widget.zoom?.addListener(_loadDetail);
    _load();
  }

  @override
  void didUpdateWidget(ReaderPage old) {
    super.didUpdateWidget(old);
    if (widget.oneAtATime && widget.visible && !old.visible && MediaQuery.accessibleNavigationOf(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _words.currentContext?.findRenderObject()?.sendSemanticsEvent(const FocusSemanticEvent()));
    }
    if (old.zoom != widget.zoom) {
      old.zoom?.removeListener(_loadDetail);
      widget.zoom?.addListener(_loadDetail);
    }
    if (old.page != widget.page || old.width != widget.width || _epoch != _book.epoch) {
      if (old.page != widget.page || _book.reflowable) _info = _book.infoNow(widget.page);
      _epoch = _book.epoch;
      _detail?.dispose();
      _detail = null;
      _load();
    }
  }

  @override
  void dispose() {
    widget.zoom?.removeListener(_loadDetail);
    _image?.dispose();
    _detail?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final page = widget.page, width = widget.width, epoch = _epoch;
    bool stale() => !mounted || page != widget.page || width != widget.width || epoch != _epoch;
    ui.Image? image;
    var failed = false;
    try {
      image = await _book.image(page, width, forEpoch: epoch, isStale: stale, visible: widget.visible);
    } on EngineException {
      failed = true;
    }
    if (stale()) {
      image?.dispose();
      return;
    }
    if (image != null || failed) {
      setState(() {
        _image?.dispose();
        _image = image;
        _failed = failed;
      });
    }
    final info = await _book.info(page);
    if (!stale() && info != null) setState(() => _info = info);
  }

  /// After zooming in, redraws just the visible part at full sharpness.
  Future<void> _loadDetail() async {
    final zoom = widget.zoom!.value;
    final request = ++_detailRequest;
    if (zoom.scale <= 1.05) {
      if (_detail != null) {
        setState(() {
          _detail!.dispose();
          _detail = null;
        });
      }
      return;
    }
    final page = Offset.zero & (_book.pageSize(widget.page) * _scale);
    final visible = zoom.visible.intersect(page);
    if (visible.isEmpty) return;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final unit = Rect.fromLTRB(visible.left / _scale, visible.top / _scale, visible.right / _scale, visible.bottom / _scale);
    try {
      final image = await _book.detail(widget.page, unit, _scale * zoom.scale * ratio, forEpoch: _epoch, isStale: () => !mounted || request != _detailRequest);
      if (image == null) return;
      if (!mounted || request != _detailRequest) {
        image.dispose();
        return;
      }
      setState(() {
        _detail?.dispose();
        _detail = image;
        _detailRect = visible;
      });
    } on EngineException {
      // The softer image stays.
    }
  }

  // Text geometry -----------------------------------------------------------------

  int? _charAt(Offset local, {double reach = 24}) {
    final text = _info?.text;
    if (text == null) return null;
    final x = local.dx / _scale, y = local.dy / _scale;
    int? best;
    var bestDistance = reach / _scale;
    for (var i = 0; i < text.length; i++) {
      final l = text.boxes[i * 4], t = text.boxes[i * 4 + 1], r = text.boxes[i * 4 + 2], b = text.boxes[i * 4 + 3];
      final dx = x < l ? l - x : (x > r ? x - r : 0.0), dy = y < t ? t - y : (y > b ? y - b : 0.0);
      // Prefer the same line over a nearer character on the next one.
      final distance = math.sqrt(dx * dx + 4 * dy * dy);
      if (distance < bestDistance) {
        bestDistance = distance;
        best = i;
        if (distance == 0) break;
      }
    }
    return best;
  }

  (int, int) _wordAt(int index) {
    final text = _info!.text;
    bool inWord(int i) {
      final c = text.codepoints[i];
      return PageText.isSignificant(c) &&
              !const {0x2E, 0x2C, 0x3B, 0x3A, 0x21, 0x3F, 0x22, 0x201C, 0x201D, 0x28, 0x29, 0x5B, 0x5D, 0x2014, 0x2013, 0x2026, 0x3001, 0x3002}.contains(c) ||
          c == 0xAD ||
          c == 0x2D;
    }

    if (!inWord(index)) return (index, index + 1);
    var start = index, end = index + 1;
    bool breaks(int i) => text.endsLine(i) && text.codepoints[i] != 0xAD && text.codepoints[i] != 0x2D;
    while (start > 0 && inWord(start - 1) && !breaks(start - 1)) {
      start--;
    }
    while (end < text.length && inWord(end) && !breaks(end - 1)) {
      end++;
    }
    return (start, end);
  }

  /// One box per line for characters [start, end), in widget coordinates.
  List<Rect> _boxes(int start, int end) {
    final text = _info!.text;
    final lines = <Rect>[];
    Rect? line;
    for (var i = start; i < end && i < text.length; i++) {
      final box = Rect.fromLTRB(text.boxes[i * 4], text.boxes[i * 4 + 1], text.boxes[i * 4 + 2], text.boxes[i * 4 + 3]);
      if (box.width > 0 || box.height > 0) line = line == null ? box : line.expandToInclude(box);
      if (text.endsLine(i) && line != null) {
        lines.add(line);
        line = null;
      }
    }
    if (line != null) lines.add(line);
    return [for (final l in lines) Rect.fromLTRB(l.left * _scale, l.top * _scale, l.right * _scale, l.bottom * _scale)];
  }

  // Gestures ------------------------------------------------------------------------

  (int, int)? _pressed;

  void _startSelection(LongPressStartDetails details) {
    final i = _charAt(details.localPosition);
    if (i == null) return;
    Feedback.forLongPress(context);
    _pressed = _wordAt(i);
    _book.selection = TextSelectionOnPage(widget.page, _pressed!.$1, _pressed!.$2);
  }

  void _extendSelection(LongPressMoveUpdateDetails details) {
    final origin = _pressed, i = _charAt(details.localPosition, reach: 80);
    if (origin == null || i == null) return;
    final word = _wordAt(i);
    _book.selection = TextSelectionOnPage(widget.page, math.min(origin.$1, word.$1), math.max(origin.$2, word.$2));
  }

  void _dragHandle(bool isStart, Offset global) {
    final selection = _book.selection;
    if (selection == null) return;
    final local = (context.findRenderObject()! as RenderBox).globalToLocal(global);
    // The finger holds the handle below the line, so aim a little higher.
    final i = _charAt(local.translate(0, -26), reach: 200);
    if (i == null) return;
    final next = isStart
        ? TextSelectionOnPage(widget.page, math.min(i, selection.end - 1), selection.end)
        : TextSelectionOnPage(widget.page, selection.start, math.max(i + 1, selection.start + 1));
    if (next.start != selection.start || next.end != selection.end) _book.selection = next;
  }

  void _tap(TapUpDetails details) {
    final info = _info;
    PageLink? link;
    Mark? mark;
    if (info != null) {
      final x = details.localPosition.dx / _scale, y = details.localPosition.dy / _scale, slack = 6 / _scale;
      link = info.links.where((l) => x >= l.left - slack && x <= l.right + slack && y >= l.top - slack && y <= l.bottom + slack).firstOrNull;
      if (link == null) {
        for (final m in _marksHere) {
          final range = info.range(m.start, m.end);
          if (range != null && _boxes(range.$1, range.$2).any((r) => r.inflate(4).contains(details.localPosition))) mark = m;
        }
      }
    }
    widget.onTap(PageTap(widget.page, details.globalPosition, link: link, mark: mark));
  }

  Iterable<Mark> get _marksHere {
    final section = _book.sectionOf(widget.page);
    return widget.marks.where((m) => m.color != null && m.section == section);
  }

  @override
  Widget build(BuildContext context) {
    final book = _book;
    final theme = book.style.theme;
    final paper = book.reflowable || book.tinted ? theme.paper : const Color(0xFFFFFFFF);
    final dark = paper.computeLuminance() < 0.25;
    final size = book.pageSize(widget.page) * _scale;
    final info = _info;
    final selection = book.selection?.ref == widget.page ? book.selection : null;
    final spot = book.spotlight;
    final overlays = <(Color, List<Rect>)>[];
    var selected = const <Rect>[];
    if (info != null) {
      for (final mark in _marksHere) {
        final range = info.range(mark.start, mark.end);
        if (range == null) continue;
        final color = HighlightColor.of(mark.color).on(dark: dark), boxes = _boxes(range.$1, range.$2);
        overlays.add((color, boxes));
        if (mark.note.isNotEmpty) {
          // A line under the words shows that there is a note to read.
          final line = Color.lerp(color, dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000), 0.5)!;
          overlays.add((line, [for (final box in boxes) Rect.fromLTRB(box.left, box.bottom - 2, box.right, box.bottom)]));
        }
      }
      if (spot != null && spot.section == book.sectionOf(widget.page)) {
        final range = info.range(spot.start, spot.end);
        if (range != null) overlays.add((dark ? const Color(0xFF5B4A1E) : const Color(0xFFFFD58A), _boxes(range.$1, range.$2)));
      }
      if (selection != null) {
        selected = _boxes(selection.start, selection.end);
        overlays.add((dark ? const Color(0xFF4B4754) : const Color(0xFFD6D3DE), selected));
      }
    }
    final accent = theme.accent;
    return SizedBox(
      width: size.width,
      height: book.shownHeight(widget.page) * _scale,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: _tap,
            onLongPressStart: _startSelection,
            onLongPressMoveUpdate: _extendSelection,
            child: Semantics(
              key: _words,
              label: info == null
                  ? null
                  : info.text.length < 1
                  ? 'Page without text'
                  : info.text.substring(0, info.text.length),
              textDirection: TextDirection.ltr,
              child: RepaintBoundary(child: CustomPaint(painter: _PagePainter(_image, size, _detail, _detailRect, overlays, paper, dark))),
            ),
          ),
          if (_failed)
            Center(
              child: Text(
                'This page could not be drawn.',
                style: TextStyle(fontFamily: 'Atkinson', fontSize: 14, color: theme.ink),
              ),
            ),
          if (selected.isNotEmpty) ...[
            _Handle(at: selected.first.bottomLeft, isStart: true, color: accent, onDrag: (g) => _dragHandle(true, g)),
            _Handle(at: selected.last.bottomRight, isStart: false, color: accent, onDrag: (g) => _dragHandle(false, g)),
          ],
        ],
      ),
    );
  }
}

class _PagePainter extends CustomPainter {
  const _PagePainter(this.image, this.imageSize, this.detail, this.detailRect, this.overlays, this.paper, this.dark);
  final ui.Image? image, detail;
  final Size imageSize;
  final Rect detailRect;
  final List<(Color, List<Rect>)> overlays;
  final Color paper;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size;
    canvas.clipRect(whole);
    canvas.drawRect(whole, Paint()..color = paper);
    final smooth = Paint()..filterQuality = FilterQuality.medium;
    void draw(ui.Image image, Rect target) => canvas.drawImageRect(image, Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()), target, smooth);
    if (image != null) draw(image!, Offset.zero & imageSize);
    if (detail != null) draw(detail!, detailRect);
    // Multiplying (or screening, on dark paper) colours the paper, not the ink.
    for (final (color, boxes) in overlays) {
      final paint = Paint()
        ..color = color
        ..blendMode = dark ? BlendMode.screen : BlendMode.multiply;
      // One shape whose lines meet, so that no seam shows between them.
      final shape = Path();
      for (var i = 0; i < boxes.length; i++) {
        final box = boxes[i], gap = i + 1 < boxes.length ? boxes[i + 1].top - box.bottom : double.infinity;
        shape.addRect(Rect.fromLTRB(box.left - 1, box.top, box.right + 1, gap.abs() < box.height * 0.2 ? box.bottom + gap : box.bottom));
      }
      canvas.drawPath(shape, paint);
    }
  }

  @override
  bool shouldRepaint(_PagePainter old) =>
      old.image != image ||
      old.detail != detail ||
      old.detailRect != detailRect ||
      old.paper != paper ||
      old.overlays.length != overlays.length ||
      !_same(old.overlays, overlays);

  static bool _same(List<(Color, List<Rect>)> a, List<(Color, List<Rect>)> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i].$1 != b[i].$1 || a[i].$2.length != b[i].$2.length) return false;
      for (var k = 0; k < a[i].$2.length; k++) {
        if (a[i].$2[k] != b[i].$2[k]) return false;
      }
    }
    return true;
  }
}

class _Handle extends StatelessWidget {
  const _Handle({required this.at, required this.isStart, required this.color, required this.onDrag});
  final Offset at;
  final bool isStart;
  final Color color;
  final ValueChanged<Offset> onDrag;

  @override
  Widget build(BuildContext context) => Positioned(
    left: at.dx - 24,
    top: at.dy - 4,
    width: 48,
    height: 48,
    child: RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      gestures: {
        _EagerPan: GestureRecognizerFactoryWithHandlers<_EagerPan>(_EagerPan.new, (pan) => pan.onUpdate = (d) => onDrag(d.globalPosition)),
      },
      child: Semantics(
        label: isStart ? 'Start of selection' : 'End of selection',
        child: CustomPaint(painter: _HandlePainter(color, isStart)),
      ),
    ),
  );
}

/// Wins over page turning the moment the handle is touched.
class _EagerPan extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _HandlePainter extends CustomPainter {
  const _HandlePainter(this.color, this.isStart);
  final Color color;
  final bool isStart;

  @override
  void paint(Canvas canvas, Size size) {
    const r = 9.0;
    final x = size.width / 2, center = Offset(isStart ? x - r : x + r, 4 + r);
    final paint = Paint()..color = color;
    canvas.drawCircle(center, r, paint);
    canvas.drawRect(isStart ? Rect.fromLTWH(x - r, 4, r, r) : Rect.fromLTWH(x, 4, r, r), paint);
  }

  @override
  bool shouldRepaint(_HandlePainter old) => old.color != color || old.isStart != isStart;
}
