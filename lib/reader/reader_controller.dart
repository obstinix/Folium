import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import 'package:rubrium_engine/rubrium_engine.dart';

import '../core/failure.dart';
import '../core/format.dart';
import '../library/library_repository.dart';
import '../storage/database.dart';
import 'engine_tasks.dart';
import 'engine_worker.dart';
import 'reading_style.dart';

typedef PageRef = ({int chapter, int page});

/// A place that survives layout changes. In reflowable books [section] is the
/// chapter and [offset] counts characters; elsewhere [section] is the page.
typedef Place = ({int section, int offset, int pictures});

class TextSelectionOnPage {
  const TextSelectionOnPage(this.ref, this.start, this.end);
  final PageRef ref;
  final int start, end;
}

/// An open book: its layout, position, page images and text.
///
/// Pages are addressed by a virtual index around [anchor]. That lets a book
/// open on its saved page before the chapters ahead of it have been laid out.
class ReaderController extends ChangeNotifier {
  ReaderController({required this.book, required this.library, required this.path, required this.fontDirectory});

  static const base = 100000;

  final Book book;
  final LibraryRepository library;
  final String path;
  final String fontDirectory;

  late final format = BookFormat.byName(book.format)!;
  late final EngineWorker _worker;
  bool _opened = false;
  bool _disposed = false;

  bool reflowable = true;
  bool ready = false;

  /// Grows with every new layout; pages of older epochs are out of date.
  int epoch = 0;
  int _requested = 0;

  /// Changes whenever the view has to be rebuilt around [anchor].
  int generation = 0;

  List<int?> _counts = const [];
  PageRef anchor = (chapter: 0, page: 0);
  int index = base;
  late Place _place = (section: book.section, offset: book.offset, pictures: book.pictures);
  int first = base, last = base;

  List<OutlineEntry> outline = const [];
  ReadingStyle style = const ReadingStyle();
  Size _viewport = Size.zero;
  double _topMargin = 0;
  final _backStack = <Place>[];

  Future<void> open({String? password}) async {
    try {
      _worker = await EngineWorker.open(path, format.engineKind, password: password, fontDirectory: fontDirectory);
    } on EngineException catch (error) {
      throw Failure.from(error);
    }
    _opened = true;
    if (_disposed) {
      await _worker.close();
      return;
    }
    final shape = await _worker.run(describe());
    reflowable = shape.reflowable;
    if (!reflowable) {
      if (shape.pages == 0) throw const Failure('There are no pages in this file.');
      _counts = [shape.pages];
      anchor = (chapter: 0, page: book.section.clamp(0, shape.pages - 1));
      if (book.pageCount != shape.pages) unawaited(library.setPageCount(book.id, shape.pages));
    }
    unawaited(library.markOpened(book.id));
  }

  // Layout ----------------------------------------------------------------------

  /// Applies [newStyle] for a page of [viewport]. The old page stays on screen
  /// until the new one has been drawn.
  Future<void> configure(ReadingStyle newStyle, Size viewport, PageLayout layout, double pixelRatio) async {
    final previous = style;
    style = newStyle;
    _viewport = viewport;
    _pixelRatio = pixelRatio;
    if (!reflowable) {
      if (!ready) {
        try {
          _defaultSize = await _worker.run(measure(0, anchor.page));
        } on EngineException catch (error) {
          throw Failure.from(error);
        }
        if (_disposed) return;
        _sizes[anchor.page] = _defaultSize;
        ready = true;
        _updateBounds();
        notifyListeners();
        unawaited(_measureRest());
        unawaited(_loadOutline());
      } else if (previous.theme.paper != newStyle.theme.paper || previous.theme.ink != newStyle.theme.ink || previous.tintDocuments != newStyle.tintDocuments) {
        _images.clear();
        epoch = ++_requested;
        notifyListeners();
      } else if (previous.flow != newStyle.flow) {
        _reanchor(current);
      }
      return;
    }

    if (ready && !_placeKnown) await save();
    if (_disposed) return;
    final request = ++_requested;
    final key = _layoutKey(layout);
    final cached = await library.pageCounts(book.id, key);
    if (_disposed || request != _requested) return;
    try {
      final result = await _worker.run(relayout(layout, _place.section, _place.offset, _place.pictures), isStale: () => request != _requested);
      if (result.chapters == 0) throw const Failure('There are no pages in this file.');
      final counts = List<int?>.filled(result.chapters, null);
      if (cached != null && cached.length == result.chapters) counts.setAll(0, cached);
      counts[result.chapter] = result.count;
      final page = (chapter: result.chapter, page: result.page);
      // Draw the first page before switching, so nothing flashes.
      final image = await _draw(page, _fullPage(page), request, newCount: result.count);
      if (_disposed || request != _requested) {
        image?.dispose();
        return;
      }
      _infos.clear();
      _used.removeWhere((key, _) => key.$1 != request);
      _layoutId = request;
      _topMargin = layout.topMargin;
      _images.clear();
      if (image != null) _images.put(_imageKey(request, page), image);
      _counts = counts;
      anchor = page;
      index = base;
      epoch = request;
      generation++;
      selection = null;
      ready = true;
      _updateBounds();
      notifyListeners();
      unawaited(_countAll(request, key));
    } on WorkCancelled {
      // A newer layout took over.
    } on EngineException catch (error) {
      throw Failure.from(error);
    }
  }

  /// Raise when the engine lays out pages differently, so that page counts
  /// stored by an older version are not trusted.
  static const _layoutRevision = 4;
  String _layoutKey(PageLayout l) =>
      sha1.convert(utf8.encode('$_layoutRevision|${l.width}|${l.height}|${l.fontSize}|${l.publisherStyles}|${l.css}')).toString();

  Future<void> _countAll(int request, String key) async {
    bool stale() => _disposed || request != _requested;
    final here = anchor.chapter;
    final order = [for (var c = 0; c < _counts.length; c++) c]..sort((a, b) => (a - here).abs() - (b - here).abs());
    final complete = _counts.every((c) => c != null);
    try {
      for (final chapter in order) {
        if (_counts[chapter] != null) continue;
        final near = (chapter - here).abs() <= 1;
        final count = await _worker.run(countPages(chapter), priority: near ? WorkPriority.visible : WorkPriority.background, isStale: stale);
        if (stale()) return;
        _counts[chapter] = count;
        if (near) {
          _updateBounds();
          notifyListeners();
        }
      }
      _updateBounds();
      notifyListeners();
      if (!complete) await library.savePageCounts(book.id, key, [for (final c in _counts) c!]);
      if (totalPages != null && book.pageCount == null) unawaited(library.setPageCount(book.id, totalPages!));
      await _loadOutline();
    } on WorkCancelled {
      // Closed or laid out again.
    } on EngineException {
      // A damaged chapter: the pages found so far stay readable.
    }
  }

  Future<void> _loadOutline() async {
    final request = _requested;
    try {
      final entries = await _worker.run(readOutline(), priority: WorkPriority.background, isStale: () => _disposed || request != _requested);
      if (_disposed || request != _requested) return;
      outline = entries;
      notifyListeners();
    } on Exception {
      // No usable table of contents.
    }
  }

  void _updateBounds() {
    first = base - anchor.page;
    for (var c = anchor.chapter - 1; c >= 0 && _counts[c] != null; c--) {
      first -= _counts[c]!;
    }
    last = base - anchor.page - 1;
    for (var c = anchor.chapter; c < _counts.length && _counts[c] != null; c++) {
      last += _counts[c]!;
    }
  }

  // Position --------------------------------------------------------------------

  /// The page at a virtual index, or null if it does not exist or its chapter
  /// has not been laid out yet.
  PageRef? refAt(int index) {
    if (index < first || index > last) return null;
    var chapter = anchor.chapter, page = anchor.page + index - base;
    while (page < 0) {
      page += _counts[--chapter]!;
    }
    while (page >= _counts[chapter]!) {
      page -= _counts[chapter++]!;
    }
    return (chapter: chapter, page: page);
  }

  /// Neighbours of any page whose chapters have been laid out.
  PageRef? refAfter(PageRef ref) {
    if (ref.page + 1 < (_counts[ref.chapter] ?? 0)) return (chapter: ref.chapter, page: ref.page + 1);
    return ref.chapter + 1 < _counts.length ? (chapter: ref.chapter + 1, page: 0) : null;
  }

  PageRef? refBefore(PageRef ref) {
    if (ref.page > 0) return (chapter: ref.chapter, page: ref.page - 1);
    final count = ref.chapter == 0 ? null : _counts[ref.chapter - 1];
    return count == null ? null : (chapter: ref.chapter - 1, page: count - 1);
  }

  PageRef get current => refAt(index) ?? anchor;
  Place get place => _place;
  int? get totalPages => _counts.isEmpty || _counts.contains(null) ? null : _counts.fold<int>(0, (sum, c) => sum + c!);
  int get chapterCount => _counts.length;
  int? pagesIn(int chapter) => _counts[chapter];

  /// Zero-based number of [ref] in the whole book, once every chapter is known.
  int? absolutePage(PageRef ref) {
    var pages = ref.page;
    for (var c = 0; c < ref.chapter; c++) {
      final count = _counts[c];
      if (count == null) return null;
      pages += count;
    }
    return totalPages == null ? null : pages;
  }

  PageRef refOfAbsolute(int page) {
    var chapter = 0;
    while (chapter < _counts.length - 1 && page >= _counts[chapter]!) {
      page -= _counts[chapter++]!;
    }
    return (chapter: chapter, page: math.min(page, _counts[chapter]! - 1));
  }

  double get progress {
    final here = current;
    final total = totalPages, page = absolutePage(here);
    if (here.chapter == _counts.length - 1 && here.page == (_counts.last ?? 0) - 1) return 1;
    if (total != null && page != null) return total <= 1 ? 1 : page / (total - 1);
    return (here.chapter + here.page / math.max(1, _counts[here.chapter] ?? 1)) / _counts.length;
  }

  int sectionOf(PageRef ref) => reflowable ? ref.chapter : ref.page;

  /// Contents entry that [ref] falls under.
  OutlineEntry? entryFor(PageRef ref) {
    OutlineEntry? found;
    for (final e in outline) {
      if (e.chapter < 0) continue;
      if (e.chapter > ref.chapter || (e.chapter == ref.chapter && e.page > ref.page)) break;
      found = e;
    }
    return found;
  }

  Timer? _saveTimer;

  /// The reader has come to rest on [newIndex].
  void settle(int newIndex) {
    if (newIndex == index || refAt(newIndex) == null) return;
    index = newIndex;
    pageTurns++;
    _placeKnown = false;
    selection = null;
    notifyListeners();
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 350), save);
  }

  int pageTurns = 0;
  bool _placeKnown = true;

  /// Records the position. Safe to call at any time.
  Future<void> save() async {
    _saveTimer?.cancel();
    if (!ready || _disposed && _placeKnown) return;
    final ref = current, request = _requested, share = progress;
    if (!_placeKnown) {
      try {
        final known = _infos[ref];
        final (offset, pictures) = !reflowable
            ? (0, 0)
            : known != null
            ? (known.start, known.pictures)
            : await _worker.run(startOf(ref.chapter, ref.page), isStale: () => request != _requested);
        if (ref != current && !_disposed) return;
        _place = (section: sectionOf(ref), offset: offset, pictures: pictures);
        _placeKnown = true;
      } on Exception {
        return;
      }
    }
    await library.savePosition(book.id, section: _place.section, offset: _place.offset, pictures: _place.pictures, progress: share);
  }

  void _reanchor(PageRef ref) {
    anchor = ref;
    index = base;
    generation++;
    _updateBounds();
    notifyListeners();
  }

  Future<PageRef> locatePlace(Place place) async {
    if (!reflowable) return (chapter: 0, page: place.section.clamp(0, _counts[0]! - 1));
    final chapter = place.section.clamp(0, _counts.length - 1);
    final page = await _worker.run(locate(chapter, place.offset, place.pictures));
    _counts[chapter] ??= await _worker.run(countPages(chapter));
    return (chapter: chapter, page: page.clamp(0, _counts[chapter]! - 1));
  }

  /// Jumps to [ref]. With [remember], "back" returns to where the jump began.
  Future<void> goTo(PageRef ref, {bool remember = true}) async {
    if (_counts[ref.chapter] == null) {
      final count = await _worker.run(countPages(ref.chapter));
      if (_disposed) return;
      _counts[ref.chapter] ??= count;
    }
    if (remember && ref != current) {
      await save();
      _backStack.add(_place);
      if (_backStack.length > 20) _backStack.removeAt(0);
    }
    _placeKnown = false;
    selection = null;
    _reanchor((chapter: ref.chapter, page: ref.page.clamp(0, _counts[ref.chapter]! - 1)));
    await save();
  }

  Future<void> followLink(PageLink link) async {
    final (chapter, page) = reflowable ? await _worker.run(placeWithContent(link.chapter, link.page, link.y + _topMargin)) : (link.chapter, link.page);
    await goTo((chapter: chapter, page: page));
  }

  Future<void> goToPlace(Place place, {bool remember = true}) async => goTo(await locatePlace(place), remember: remember);

  bool get canGoBack => _backStack.isNotEmpty;
  Future<void> goBack() async {
    if (_backStack.isEmpty) return;
    await goToPlace(_backStack.removeLast(), remember: false);
  }

  void forgetBack() {
    if (_backStack.isEmpty) return;
    _backStack.clear();
    notifyListeners();
  }

  // Page sizes (fixed pages) --------------------------------------------------------

  (double, double) _defaultSize = (612, 792);
  final _sizes = <int, (double, double)>{};

  Size pageSize(PageRef ref) {
    if (reflowable) return _viewport;
    final (w, h) = _sizes[ref.page] ?? _defaultSize;
    return Size(math.max(1, w), math.max(1, h));
  }

  // Scrolled book pages end where their content does, so that no gap shows
  // where one page meets the next.

  int _layoutId = 0;
  final _used = <(int, PageRef), double>{};
  (int, double)? _firstLineTop;

  /// Height the page takes on screen, in page units.
  double shownHeight(PageRef ref) => _used[(_layoutId, ref)] ?? pageSize(ref).height;

  void _trim(PageRef ref, PageInfo info, RenderedPage drawn, int layout, {required bool chapterEnd}) {
    final full = _viewport.height;
    final text = info.text;
    final pitch = style.lineHeight * style.fontSize;
    var used = 0.0;
    if (text.length > 0) {
      final box = text.boxes;
      (double, double) line(int step, int from) {
        // Top of the line's tallest character and right edge of the line.
        var top = box[from * 4 + 1], right = 0.0;
        final middle = (box[from * 4 + 1] + box[from * 4 + 3]) / 2;
        for (var i = from; i >= 0 && i < text.length && box[i * 4 + 1] < middle && box[i * 4 + 3] > middle; i += step) {
          top = math.min(top, box[i * 4 + 1]);
          right = math.max(right, box[i * 4 + 2]);
        }
        return (top, right);
      }

      final last = text.length - 1;
      final height = box[last * 4 + 3] - box[last * 4 + 1];
      if (ref.page > 0) _firstLineTop = (layout, line(1, 0).$1);
      final firstTop = _firstLineTop?.$1 == layout ? _firstLineTop!.$2 : (pitch - height) / 2 - 3;
      final (top, right) = line(-1, last);
      used = top + pitch - firstTop;
      if (right < _viewport.width * 0.8) used += style.paragraphSpacing * style.fontSize;
    }
    used = math.max(used, drawn.inkHeight() / drawn.height * full + 4);
    if (chapterEnd) used += pitch * 2.5;
    _used[(layout, ref)] = used.clamp(40.0, full * 1.5);
  }

  Future<void> _measureRest() async {
    const step = 50;
    final total = _counts[0]!;
    try {
      // Pages around the reader first, so that they rarely change shape in view.
      final start = anchor.page ~/ step;
      final blocks = [for (var b = 0; b * step < total; b++) b]..sort((a, b) => (a - start).abs() - (b - start).abs());
      for (final (n, block) in blocks.indexed) {
        final from = block * step, to = math.min(total, from + step);
        final sizes = await _worker.run(measureAll(from, to), priority: n == 0 ? WorkPriority.nearby : WorkPriority.background, isStale: () => _disposed);
        if (_disposed) return;
        var changed = false;
        for (final (i, size) in sizes.indexed) {
          changed |= size != (_sizes[from + i] ?? _defaultSize);
          _sizes[from + i] = size;
        }
        if (changed) notifyListeners();
      }
    } on Exception {
      // Unmeasured pages use the first page's shape.
    }
  }

  // Images -----------------------------------------------------------------------

  double _pixelRatio = 2;
  final _images = _ImageCache(8);

  String _imageKey(int epoch, PageRef ref, [int width = 0]) => '$epoch/${ref.chapter}/${ref.page}/$width';

  /// Where and how large to draw. Units are device pixels.
  ({double scale, int x, int y, int width, int height}) _fullPage(PageRef ref, [double? logicalWidth]) {
    final size = pageSize(ref);
    final scale = (logicalWidth ?? size.width) / size.width * _pixelRatio;
    // Huge or very long pages are capped; zooming draws them sharp again.
    final limited = math.min(scale, math.min(4096 / size.width, 4096 / size.height));
    return (scale: limited, x: 0, y: 0, width: math.max(1, (size.width * limited).round()), height: math.max(1, (size.height * limited).round()));
  }

  ui.Image? cachedImage(PageRef ref, double width) => _images[_imageKey(epoch, ref, _widthKey(width))]?.clone();
  int _widthKey(double width) => reflowable ? 0 : width.round();

  /// Draws a page [width] logical pixels wide. The caller owns the image.
  Future<ui.Image?> image(PageRef ref, double width, {required int forEpoch, required bool Function() isStale, bool visible = true}) async {
    final key = _imageKey(forEpoch, ref, _widthKey(width));
    final hit = _images[key];
    if (hit != null) return hit.clone();
    final image = await _draw(ref, _fullPage(ref, width), forEpoch, isStale: isStale, priority: visible ? WorkPriority.visible : WorkPriority.nearby);
    if (image == null) return null;
    if (_disposed || forEpoch != _requested) {
      image.dispose();
      return null;
    }
    _images.put(key, image);
    return image.clone();
  }

  /// Draws the part of a page inside [region] (in page units) at [scale]
  /// device pixels per unit.
  Future<ui.Image?> detail(PageRef ref, Rect region, double scale, {required int forEpoch, required bool Function() isStale}) => _draw(
    ref,
    (
      scale: scale,
      x: (region.left * scale).round(),
      y: (region.top * scale).round(),
      width: math.max(1, (region.width * scale).round()),
      height: math.max(1, (region.height * scale).round()),
    ),
    forEpoch,
    isStale: isStale,
  );

  Future<ui.Image?> _draw(
    PageRef ref,
    ({double scale, int x, int y, int width, int height}) area,
    int request, {
    bool Function()? isStale,
    WorkPriority priority = WorkPriority.visible,
    int? newCount,
  }) async {
    final theme = style.theme;
    final paper = theme.paper.toARGB32() & 0xFFFFFF, ink = theme.ink.toARGB32() & 0xFFFFFF;
    final tint = !reflowable && tinted;
    final background = reflowable || tint ? paper : 0xFFFFFF;
    try {
      final page = await _worker.run(
        renderPage(ref.chapter, ref.page, area.scale, area.x, area.y, area.width, area.height, background, ink, tint),
        priority: priority,
        isStale: () => _disposed || request != _requested || (isStale?.call() ?? false),
      );
      if (reflowable && style.flow == PageFlow.scroll && area.y == 0) {
        // While a new layout is being prepared, the known pages are the old ones.
        final layout = newCount == null ? _layoutId : request;
        if (!_used.containsKey((layout, ref))) {
          final info = newCount == null
              ? await this.info(ref, priority: priority)
              : await _worker.run(readPage(ref.chapter, ref.page, offsets: true), isStale: () => _disposed || request != _requested);
          if (info == null || request != _requested) return null;
          _trim(ref, info, page, layout, chapterEnd: ref.page + 1 == (newCount ?? _counts[ref.chapter]));
        }
      }
      final done = Completer<ui.Image>();
      ui.decodeImageFromPixels(page.rgba, page.width, page.height, ui.PixelFormat.rgba8888, done.complete);
      return await done.future;
    } on WorkCancelled {
      return null;
    }
  }

  /// Whether fixed pages take on the page colours. Comics keep their own.
  bool get tinted => style.tintDocuments && !format.isComic && style.themeId != 'day';

  // Text --------------------------------------------------------------------------

  final _infos = <PageRef, PageInfo>{};
  PageInfo? infoNow(PageRef ref) => _infos[ref];

  Future<PageInfo?> info(PageRef ref, {WorkPriority priority = WorkPriority.nearby}) async {
    final known = _infos[ref];
    if (known != null) return known;
    final request = _requested;
    try {
      final info = await _worker.run(
        readPage(ref.chapter, ref.page, offsets: reflowable),
        priority: priority,
        isStale: () => _disposed || request != _requested,
      );
      if (_disposed || request != _requested) return null;
      _infos[ref] = info;
      if (_infos.length > 24) _infos.remove(_infos.keys.first);
      return info;
    } on Exception {
      return null;
    }
  }

  TextSelectionOnPage? _selection;
  TextSelectionOnPage? get selection => _selection;
  set selection(TextSelectionOnPage? value) {
    if (identical(value, _selection)) return;
    _selection = value;
    if (!_disposed) notifyListeners();
  }

  /// The search result or spoken sentence to show on the page.
  ({int section, int start, int end})? spotlight;
  void showSpotlight(({int section, int start, int end})? value) {
    spotlight = value;
    notifyListeners();
  }

  // Search ------------------------------------------------------------------------

  /// Streams results in reading order, one batch per stretch of pages.
  Stream<List<SearchHit>> search(String query) async* {
    const step = 24;
    final request = _requested;
    for (var chapter = 0; chapter < _counts.length; chapter++) {
      final int count = _counts[chapter] ?? await _worker.run(countPages(chapter), priority: WorkPriority.nearby);
      for (var from = 0; from < count; from += reflowable ? count : step) {
        if (_disposed || request != _requested) return;
        yield await _worker.run(
          searchPages(chapter, from, reflowable ? count : math.min(count, from + step), query, sectionIsPage: !reflowable),
          priority: WorkPriority.nearby,
          isStale: () => _disposed || request != _requested,
        );
      }
    }
  }

  Future<void> close() async {
    await save();
    dispose();
    await _closing;
  }

  Future<void>? _closing;

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _saveTimer?.cancel();
    _images.clear();
    if (_opened) _closing = _worker.close();
    super.dispose();
  }
}

/// Keeps the most recently used page images and frees the rest.
class _ImageCache {
  _ImageCache(this.capacity);
  final int capacity;
  final _entries = <String, ui.Image>{};

  ui.Image? operator [](String key) {
    final image = _entries.remove(key);
    if (image != null) _entries[key] = image;
    return image;
  }

  void put(String key, ui.Image image) {
    _entries.remove(key)?.dispose();
    _entries[key] = image;
    while (_entries.length > capacity) {
      _entries.remove(_entries.keys.first)!.dispose();
    }
  }

  void clear() {
    for (final image in _entries.values) {
      image.dispose();
    }
    _entries.clear();
  }
}
