import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../storage/database.dart';
import '../ui/widgets.dart';
import 'page_widget.dart';
import 'reader_controller.dart';

/// Stops at the first page. The last page is handled by the item count; the
/// first cannot be, because pages before the anchor have lower indices.
class _BoundedPhysics extends ScrollPhysics {
  const _BoundedPhysics(this.firstPage, this.atOnce, {super.parent});
  final int Function() firstPage;

  /// Whether a turned page is in place at once. A screen reader does not wait
  /// for one that glides, and turns another.
  final bool Function() atOnce;

  @override
  _BoundedPhysics applyTo(ScrollPhysics? ancestor) => _BoundedPhysics(firstPage, atOnce, parent: buildParent(ancestor));

  @override
  SpringDescription get spring => atOnce() ? SpringDescription.withDampingRatio(mass: 1, stiffness: 1e6) : super.spring;

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) {
    final start = firstPage() * position.viewportDimension;
    if (value < start) return value - math.max(start, math.min(position.pixels, start));
    return super.applyBoundaryConditions(position, value);
  }
}

/// Handles for turning pages from outside the view.
class PageTurner {
  void Function(int step)? _turn;
  void turn(int step) => _turn?.call(step);
}

/// One page at a time, turned sideways.
class PagedView extends StatefulWidget {
  const PagedView({
    super.key,
    required this.controller,
    required this.marks,
    required this.turner,
    required this.insets,
    required this.footer,
    required this.onTap,
  });

  final ReaderController controller;
  final List<Mark> marks;
  final PageTurner turner;

  /// Space that fixed pages keep clear, such as a camera cutout.
  final EdgeInsets insets;

  /// Drawn in the bottom margin of flowing pages.
  final Widget Function(PageRef page) footer;
  final ValueChanged<PageTap> onTap;

  @override
  State<PagedView> createState() => _PagedViewState();
}

class _PagedViewState extends State<PagedView> {
  late PageController _pages = PageController(initialPage: widget.controller.index);
  late int _generation = widget.controller.generation;
  bool _zoomed = false;
  bool _screenReader = false;

  @override
  void initState() {
    super.initState();
    widget.turner._turn = _turn;
  }

  @override
  void didUpdateWidget(PagedView old) {
    super.didUpdateWidget(old);
    widget.turner._turn = _turn;
    if (_generation != widget.controller.generation) {
      _generation = widget.controller.generation;
      final previous = _pages;
      _pages = PageController(initialPage: widget.controller.index);
      _zoomed = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// Which page is in view, in parts of a page while one is being turned.
  double get _position {
    final known = _pages.positions.length == 1 && _pages.position.hasContentDimensions;
    return known ? _pages.page! : widget.controller.index.toDouble();
  }

  void _turn(int step) {
    final target = widget.controller.index + step;
    if (!_pages.hasClients || widget.controller.refAt(target) == null) return;
    if (_screenReader || MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(target);
    } else {
      unawaited(_pages.animateToPage(target, duration: const Duration(milliseconds: 220), curve: Curves.easeOutCubic));
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.controller;
    _screenReader = MediaQuery.accessibleNavigationOf(context);
    return PageView.builder(
      key: ValueKey(_generation),
      controller: _pages,
      physics: _zoomed ? const NeverScrollableScrollPhysics() : _BoundedPhysics(() => book.first, () => _screenReader),
      allowImplicitScrolling: true,
      itemCount: book.last + 1,
      onPageChanged: book.settle,
      itemBuilder: (context, index) {
        final page = book.refAt(index);
        if (page == null) return ColoredBox(color: book.style.theme.paper);
        // A screen reader that finds the next page before any of it is in sight
        // stays on this one. One that does not find it as soon as it moves in
        // turns a second time.
        return AnimatedBuilder(
          animation: _pages,
          builder: (_, child) => ExcludeSemantics(excluding: (index - _position).abs() > 0.999, child: child),
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (book.reflowable) {
                return Stack(
                  children: [
                    ReaderPage(
                      controller: book,
                      page: page,
                      width: constraints.maxWidth,
                      marks: widget.marks,
                      onTap: widget.onTap,
                      visible: index == book.index,
                      oneAtATime: true,
                    ),
                    Positioned(left: 0, right: 0, bottom: 0, child: IgnorePointer(child: widget.footer(page))),
                  ],
                );
              }
              return ZoomablePage(
                controller: book,
                page: page,
                area: constraints.biggest,
                insets: widget.insets,
                marks: widget.marks,
                visible: index == book.index,
                onTap: widget.onTap,
                onZoomed: (zoomed) {
                  if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
                },
              );
            },
          ),
        );
      },
    );
  }
}

/// A fixed page fitted to the screen, with pinch and double-tap zoom.
class ZoomablePage extends StatefulWidget {
  const ZoomablePage({
    super.key,
    required this.controller,
    required this.page,
    required this.area,
    required this.insets,
    required this.marks,
    required this.visible,
    required this.onTap,
    required this.onZoomed,
  });
  final ReaderController controller;
  final PageRef page;
  final Size area;
  final EdgeInsets insets;
  final List<Mark> marks;
  final bool visible;
  final ValueChanged<PageTap> onTap;
  final ValueChanged<bool> onZoomed;

  @override
  State<ZoomablePage> createState() => _ZoomablePageState();
}

class _ZoomablePageState extends State<ZoomablePage> with SingleTickerProviderStateMixin {
  final _transform = TransformationController();
  final _zoom = ValueNotifier(PageZoom.none);
  late final _animation = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
  Matrix4Tween? _tween;
  Timer? _settle, _pendingTap;
  PageTap? _firstTap;

  @override
  void initState() {
    super.initState();
    _transform.addListener(_changed);
    _animation.addListener(() => _transform.value = _tween!.transform(Curves.easeOutCubic.transform(_animation.value)));
  }

  @override
  void dispose() {
    _settle?.cancel();
    _pendingTap?.cancel();
    _animation.dispose();
    _transform.dispose();
    _zoom.dispose();
    super.dispose();
  }

  double get _scale => _transform.value.getMaxScaleOnAxis();

  void _changed() {
    widget.onZoomed(_scale > 1.02);
    _settle?.cancel();
    _settle = Timer(const Duration(milliseconds: 160), () {
      if (!mounted) return;
      final page = _pageRect();
      final view = Rect.fromPoints(_transform.toScene(Offset.zero), _transform.toScene(widget.area.bottomRight(Offset.zero)));
      _zoom.value = PageZoom(_scale, view.shift(-page.topLeft));
    });
  }

  Rect _pageRect() {
    final free = widget.insets.deflateRect(Offset.zero & widget.area);
    final size = widget.controller.pageSize(widget.page);
    final scale = math.min(free.width / size.width, free.height / size.height);
    return Alignment.center.inscribe(size * scale, free);
  }

  void _tap(PageTap tap) {
    final third = widget.area.width / 3;
    final local = (context.findRenderObject()! as RenderBox).globalToLocal(tap.global);
    final middle = local.dx > third && local.dx < third * 2;
    if (_pendingTap?.isActive ?? false) {
      _pendingTap!.cancel();
      if ((_firstTap!.global - tap.global).distance < 60) return _toggleZoom(local);
    }
    // Only the middle waits for a second tap, so turning pages stays instant.
    if (tap.link != null || tap.mark != null || (!middle && _scale <= 1.02)) return widget.onTap(tap);
    _firstTap = tap;
    _pendingTap = Timer(const Duration(milliseconds: 260), () => widget.onTap(tap));
  }

  void _toggleZoom(Offset at) {
    final Matrix4 target;
    if (_scale > 1.02) {
      target = Matrix4.identity();
    } else {
      const scale = 2.5;
      final x = (at.dx * (scale - 1)).clamp(0.0, widget.area.width * (scale - 1)), y = (at.dy * (scale - 1)).clamp(0.0, widget.area.height * (scale - 1));
      target = Matrix4.translationValues(-x, -y, 0)..scaleByDouble(scale, scale, 1, 1);
    }
    _tween = Matrix4Tween(begin: _transform.value, end: target);
    _animation.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final rect = _pageRect();
    return ValueListenableBuilder(
      valueListenable: _transform,
      builder: (_, matrix, child) =>
          InteractiveViewer(transformationController: _transform, maxScale: 8, panEnabled: matrix.getMaxScaleOnAxis() > 1.02, child: child!),
      child: SizedBox.fromSize(
        size: widget.area,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: GestureDetector(behavior: HitTestBehavior.opaque, onTapUp: (d) => _tap(PageTap(widget.page, d.globalPosition))),
            ),
            Positioned.fromRect(
              rect: rect,
              child: ReaderPage(
                controller: widget.controller,
                page: widget.page,
                width: rect.width,
                marks: widget.marks,
                onTap: _tap,
                visible: widget.visible,
                oneAtATime: true,
                zoom: _zoom,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pages one below the other. Items grow both ways from the anchor page, so
/// chapters laid out later never push the text being read.
class ScrollingView extends StatefulWidget {
  const ScrollingView({super.key, required this.controller, required this.marks, required this.turner, required this.insets, required this.onTap});
  final ReaderController controller;
  final List<Mark> marks;
  final PageTurner turner;
  final EdgeInsets insets;
  final ValueChanged<PageTap> onTap;

  @override
  State<ScrollingView> createState() => _ScrollingViewState();
}

class _ScrollingViewState extends State<ScrollingView> {
  late ScrollController _scroll = _newScroll();
  final _sideways = ScrollController();
  late int _generation = widget.controller.generation;
  final _center = GlobalKey();
  double _zoom = 1, _pinch = 1;
  Offset _focal = Offset.zero;
  int _fingers = 0;
  Size _area = Size.zero;

  static const _gap = 10.0;

  // Starts below the status bar without hiding what comes before.
  ScrollController _newScroll() => ScrollController(initialScrollOffset: -widget.insets.top, keepScrollOffset: false)..addListener(_onScroll);

  @override
  void initState() {
    super.initState();
    widget.turner._turn = _turn;
  }

  @override
  void didUpdateWidget(ScrollingView old) {
    super.didUpdateWidget(old);
    widget.turner._turn = _turn;
    if (_generation != widget.controller.generation) {
      _generation = widget.controller.generation;
      final previous = _scroll;
      _scroll = _newScroll();
      WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _sideways.dispose();
    super.dispose();
  }

  double _heightOf(PageRef page) {
    final size = widget.controller.pageSize(page);
    return widget.controller.reflowable ? widget.controller.shownHeight(page) : size.height * (_area.width * _zoom / size.width) + _gap;
  }

  /// The current page is the one crossing a line a third of the way down.
  void _onScroll() {
    final book = widget.controller;
    var line = _scroll.offset + _area.height / 3;
    var index = ReaderController.base;
    if (line >= 0) {
      for (var page = book.refAt(index); page != null && line >= _heightOf(page) && index < book.last; page = book.refAt(index)) {
        line -= _heightOf(page);
        index++;
      }
    } else {
      while (line < 0 && index > book.first) {
        index--;
        line += _heightOf(book.refAt(index)!);
      }
    }
    if (_scroll.hasClients && _scroll.position.extentAfter < 1) index = book.last;
    if (index != book.index) book.settle(index);
  }

  void _turn(int step) {
    if (!_scroll.hasClients) return;
    final target = (_scroll.offset + step * _area.height * 0.9).clamp(_scroll.position.minScrollExtent, _scroll.position.maxScrollExtent);
    MediaQuery.disableAnimationsOf(context)
        ? _scroll.jumpTo(target)
        : unawaited(_scroll.animateTo(target, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic));
  }

  void _endPinch() {
    final next = (_zoom * _pinch).clamp(1.0, 5.0);
    final ratio = next / _zoom;
    final x = (_sideways.hasClients ? _sideways.offset : 0) + _focal.dx, y = _scroll.offset + _focal.dy;
    setState(() {
      _zoom = next;
      _pinch = 1;
    });
    if (ratio == 1) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _scroll.jumpTo(y * ratio - _focal.dy);
      if (_sideways.hasClients) _sideways.jumpTo((x * ratio - _focal.dx).clamp(0, _sideways.position.maxScrollExtent));
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _area = constraints.biggest;
      final book = widget.controller;
      final width = book.reflowable ? _area.width : _area.width * _zoom;
      Widget page(int index) {
        final ref = book.refAt(index)!;
        final item = ReaderPage(controller: book, page: ref, width: width, marks: widget.marks, onTap: widget.onTap, visible: (index - book.index).abs() <= 1);
        return Padding(
          key: ValueKey(ref),
          padding: EdgeInsets.only(bottom: book.reflowable ? 0 : _gap),
          child: item,
        );
      }

      final view = CustomScrollView(
        key: ValueKey(_generation),
        controller: _scroll,
        center: _center,
        scrollCacheExtent: ScrollCacheExtent.pixels(_area.height * 0.75),
        physics: _fingers > 1 ? const NeverScrollableScrollPhysics() : const ClampingScrollPhysics(),
        slivers: [
          SliverPadding(padding: EdgeInsets.only(top: widget.insets.top)),
          SliverList.builder(itemCount: ReaderController.base - book.first, itemBuilder: (_, i) => page(ReaderController.base - 1 - i)),
          SliverList.builder(key: _center, itemCount: book.last - ReaderController.base + 1, itemBuilder: (_, i) => page(ReaderController.base + i)),
          SliverPadding(padding: EdgeInsets.only(bottom: widget.insets.bottom + 48)),
        ],
      );
      final wide = book.reflowable
          ? view
          : SingleChildScrollView(
              controller: _sideways,
              scrollDirection: Axis.horizontal,
              physics: _zoom <= 1.01 || _fingers > 1 ? const NeverScrollableScrollPhysics() : const ClampingScrollPhysics(),
              child: SizedBox(width: width, child: view),
            );
      return Listener(
        onPointerDown: (_) => setState(() => _fingers++),
        onPointerUp: (_) => setState(() => _fingers = math.max(0, _fingers - 1)),
        onPointerCancel: (_) => setState(() => _fingers = math.max(0, _fingers - 1)),
        child: GestureDetector(
          onScaleStart: book.reflowable ? null : (d) => _focal = d.localFocalPoint,
          onScaleUpdate: book.reflowable ? null : (d) => d.pointerCount > 1 ? setState(() => _pinch = d.scale) : null,
          onScaleEnd: book.reflowable ? null : (_) => _endPinch(),
          child: ClipRect(
            child: Transform.scale(
              scale: _pinch,
              alignment: Alignment(_focal.dx / math.max(1, _area.width) * 2 - 1, _focal.dy / math.max(1, _area.height) * 2 - 1),
              child: wide,
            ),
          ),
        ),
      );
    },
  );
}

/// The ribbon on a saved page.
class PageRibbon extends StatelessWidget {
  const PageRibbon({super.key, required this.color, required this.shown, required this.top});
  final Color color;
  final bool shown;
  final double top;

  @override
  Widget build(BuildContext context) => AnimatedPositioned(
    duration: const Duration(milliseconds: 220),
    curve: Curves.easeOutCubic,
    right: 22,
    top: shown ? 0 : -(top + 44),
    width: 16,
    // Ends just above the first line of text.
    height: math.max(28, top + 12) - 2,
    child: IgnorePointer(child: CustomPaint(painter: RibbonPainter(color))),
  );
}
