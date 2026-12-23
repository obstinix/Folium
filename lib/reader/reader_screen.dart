import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rubrium_engine/rubrium_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../core/failure.dart';
import '../core/state.dart';
import '../core/theme.dart';
import '../library/library_repository.dart';
import '../storage/database.dart';
import '../ui/icons.dart';
import '../ui/widgets.dart';
import 'appearance_sheet.dart';
import 'contents_sheet.dart';
import 'engine_tasks.dart';
import 'page_views.dart';
import 'page_widget.dart';
import 'reader_controller.dart';
import 'reader_controls.dart';
import 'reading_clock.dart';
import 'reading_style.dart';
import 'search_screen.dart';
import 'speech.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({super.key, required this.book, this.at});
  final Book book;
  final Mark? at;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> with WidgetsBindingObserver {
  late ReaderController _book = _newController();
  late SpeechController _speech = _newSpeech();
  late BookSearch _search = BookSearch(_book);
  // Read in initState: dispose needs it, and ref is gone by then.
  late final LibraryRepository _library;
  final _clock = ReadingClock();
  final _turner = PageTurner();
  final _keys = FocusNode();
  int _turnsCounted = 0;

  bool _open = false;
  bool _controls = false;
  Failure? _failure;
  Mark? _editing;

  // The status bar comes and goes; the page must not move when it does.
  EdgeInsets _insets = EdgeInsets.zero;
  Size _screen = Size.zero;
  Object? _configured;
  Timer? _configureTimer;
  double? _brightness;
  static int _readers = 0;

  ReaderController _newController() => ReaderController(
    book: widget.book,
    library: ref.read(libraryProvider),
    path: ref.read(libraryProvider).readable(widget.book).path,
    fontDirectory: ref.read(libraryFilesProvider).fonts.path,
  )..addListener(_bookChanged);
  SpeechController _newSpeech() =>
      SpeechController(_book, rate: ref.read(readingStyleProvider).speechRate, onSentence: _clock.touch)..addListener(_speechChanged);

  @override
  void initState() {
    super.initState();
    _library = ref.read(libraryProvider);
    WidgetsBinding.instance.addObserver(this);
    _systemBars(visible: false);
    _readers++;
    unawaited(_quietly(WakelockPlus.enable));
    unawaited(_start());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _configureTimer?.cancel();
    _recordSession();
    _speech.dispose();
    _search.dispose();
    _keys.dispose();
    _book.removeListener(_bookChanged);
    unawaited(_book.close());
    // A reader that replaces this one has already set the screen up.
    if (--_readers == 0) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      unawaited(_quietly(WakelockPlus.disable));
      if (_brightness != null) unawaited(_quietly(ScreenBrightness.instance.resetApplicationScreenBrightness));
    }
    super.dispose();
  }

  /// Screen niceties must never get in the way of reading.
  static Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } on Exception {
      // Not available on this device.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _clock.resume();
      if (!_controls) _systemBars(visible: false);
    } else if (state == AppLifecycleState.paused) {
      unawaited(_book.save());
      if (!_speech.playing) _recordSession();
    }
  }

  void _recordSession() {
    final session = _clock.stop();
    final pages = _book.pageTurns - _turnsCounted;
    _turnsCounted = _book.pageTurns;
    if (_open && session.seconds >= 10) unawaited(_library.addSession(widget.book.id, session.startedAt, session.seconds, pages));
  }

  void _systemBars({required bool visible}) => SystemChrome.setEnabledSystemUIMode(visible ? SystemUiMode.edgeToEdge : SystemUiMode.immersiveSticky);

  Future<void> _start() async {
    String? password, wrong;
    while (true) {
      try {
        await _book.open(password: password);
        break;
      } on Failure catch (failure) {
        if (!mounted) return;
        if (!failure.needsPassword) return setState(() => _failure = failure);
        password = await askText(context, title: 'Password needed', hint: 'Password', action: 'Open', obscure: true, error: wrong);
        if (!mounted) return;
        if (password == null) return Navigator.pop(context);
        wrong = 'That password did not work.';
        _replaceBook();
      }
    }
    if (!mounted) return;
    // Time spent on a password prompt is not reading.
    _clock
      ..stop()
      ..resume();
    setState(() => _open = true);
  }

  void _replaceBook() {
    _book.removeListener(_bookChanged);
    _speech.dispose();
    _book.dispose();
    _book = _newController();
    _speech = _newSpeech();
    _search = BookSearch(_book);
  }

  int _lastIndex = 0;
  bool _arrived = false;

  void _bookChanged() {
    if (!mounted) return;
    if (_book.pageTurns != _lastIndex) {
      _lastIndex = _book.pageTurns;
      _clock.touch();
    }
    if (_book.ready && !_arrived) {
      _arrived = true;
      if (widget.at case final mark?) unawaited(_goToMark(mark, remember: false));
    }
    setState(() {});
  }

  void _speechChanged() {
    if (!mounted) return;
    if (_speech.problem case final problem?) {
      _speech.problem = null;
      showMessage(context, problem);
    }
    setState(() {});
  }

  // Layout -------------------------------------------------------------------------

  void _configure(ReadingStyle style, Size size, double ratio) {
    final layout = _layout(style, size);
    final wanted = (layout, style.themeId, style.customPaper, style.customInk, style.tintDocuments, style.flow, size, ratio);
    if (wanted == _configured) return;
    final delay = _configured == null ? Duration.zero : const Duration(milliseconds: 120);
    _configured = wanted;
    _configureTimer?.cancel();
    _configureTimer = Timer(delay, () async {
      try {
        await _book.configure(style, size, layout, ratio);
      } on Failure catch (failure) {
        if (mounted) setState(() => _failure = failure);
      }
    });
  }

  PageLayout _layout(ReadingStyle style, Size size) {
    if (style.flow == PageFlow.scroll) return style.layoutFor(size, top: 0, bottom: 0, sides: _sides(style, size));
    return style.layoutFor(size, top: math.max(28, _insets.top + 12), bottom: math.max(44, _insets.bottom + 34), sides: _sides(style, size));
  }

  /// Extra margin on wide screens, so that lines never get too long to follow.
  double _sides(ReadingStyle style, Size size) {
    final measure = style.fontSize * 38;
    return math.max(math.max(_insets.left, _insets.right), (size.width - 2 * style.margin - measure) / 2);
  }

  void _measureScreen(BuildContext context) {
    final size = MediaQuery.sizeOf(context), padding = MediaQuery.viewPaddingOf(context);
    if (size != _screen) {
      _screen = size;
      _insets = padding;
    } else {
      _insets = EdgeInsets.fromLTRB(
        math.max(_insets.left, padding.left),
        math.max(_insets.top, padding.top),
        math.max(_insets.right, padding.right),
        math.max(_insets.bottom, padding.bottom),
      );
    }
  }

  void _applyBrightness(double? value) {
    if (value == _brightness) return;
    _brightness = value;
    unawaited(
      _quietly(
        () => value == null ? ScreenBrightness.instance.resetApplicationScreenBrightness() : ScreenBrightness.instance.setApplicationScreenBrightness(value),
      ),
    );
  }

  // Actions ------------------------------------------------------------------------

  void _showControls(bool show) {
    if (_controls == show) return;
    setState(() => _controls = show);
    _systemBars(visible: show);
  }

  void _tap(PageTap tap) {
    if (_book.selection != null || _editing != null) {
      _book.selection = null;
      setState(() => _editing = null);
      return;
    }
    if (_book.spotlight != null && !_speech.active) _book.showSpotlight(null);
    if (tap.link case final link?) {
      if (link.uri.isEmpty) {
        if (link.chapter >= 0) unawaited(_book.followLink(link));
      } else {
        unawaited(_openLink(link.uri));
      }
      return;
    }
    if (tap.mark != null) return setState(() => _editing = tap.mark);
    final width = MediaQuery.sizeOf(context).width;
    if (_controls) {
      _showControls(false);
    } else if (ref.read(readingStyleProvider).flow == PageFlow.paged && tap.global.dx < width * 0.28) {
      _turn(-1);
    } else if (ref.read(readingStyleProvider).flow == PageFlow.paged && tap.global.dx > width * 0.72) {
      _turn(1);
    } else {
      _showControls(true);
    }
  }

  void _turn(int step) {
    _book.forgetBack();
    _turner.turn(step);
  }

  Future<void> _openLink(String uri) async {
    final target = Uri.tryParse(uri);
    if (target == null || !const {'http', 'https', 'mailto'}.contains(target.scheme)) return;
    if (await confirm(context, title: 'Leave the book?', body: uri, action: 'Open link')) {
      await _quietly(() => launchUrl(target, mode: LaunchMode.externalApplication));
    }
  }

  Future<void> _goToMark(Mark mark, {bool remember = true}) =>
      _book.goToPlace((section: mark.section, offset: mark.start, pictures: mark.color == null ? mark.start - mark.end : 0), remember: remember);

  List<Mark> get _marks => ref.read(marksProvider(widget.book.id)).value ?? const [];

  PageRef? _loading;

  /// Whether the page carries a bookmark is only known once its text is.
  void _loadInfo(PageRef page) {
    if (_loading == page) return;
    _loading = page;
    unawaited(
      _book.info(page).then((info) {
        if (_loading == page) _loading = null;
        if (mounted && info != null) setState(() {});
      }),
    );
  }

  Mark? _bookmarkHere(List<Mark> marks) {
    final page = _book.current, section = _book.sectionOf(page);
    final info = _book.infoNow(page);
    return marks.where((m) {
      if (m.color != null || m.section != section) return false;
      if (!_book.reflowable) return true;
      if (info == null) {
        _loadInfo(page);
        return false;
      }
      final pictures = m.start - m.end;
      if (info.pictures > 0) return m.start == info.start && pictures == info.pictures;
      if (pictures > 0 && info.picturesBefore > 0 && m.start == info.start) return false;
      return m.start >= info.start && m.start < math.max(info.start + 1, info.offsetAt(info.text.length));
    }).firstOrNull;
  }

  Future<void> _toggleBookmark() async {
    final existing = _bookmarkHere(_marks);
    if (existing != null) return _library.removeMark(existing.id);
    final page = _book.current;
    final info = await _book.info(page);
    if (info == null) return;
    var end = 0;
    for (var letters = 0; end < info.text.length && letters < 90; end++) {
      letters++;
    }
    final text = info.text.substring(0, end).replaceAll('\n', ' ').trim();
    final number = _book.absolutePage(page);
    await _library.addMark(
      book: widget.book.id,
      section: _book.sectionOf(page),
      start: info.start,
      end: info.start - info.pictures,
      quote: text.isEmpty ? (number == null ? 'Bookmark' : 'Page ${number + 1}') : text,
      chapterTitle: _chapterTitle(page),
    );
  }

  String? _chapterTitle(PageRef page) {
    final title = _book.entryFor(page)?.title;
    return title == null || title.isEmpty ? null : title;
  }

  Future<({int start, int end, String quote, PageRef page})?> _selected() async {
    final selection = _book.selection;
    final info = selection == null ? null : await _book.info(selection.ref);
    if (selection == null || info == null) return null;
    return (
      start: info.offsetAt(selection.start),
      end: info.offsetAt(selection.end),
      quote: info.text.substring(selection.start, selection.end).trim(),
      page: selection.ref,
    );
  }

  Future<void> _onSelectionAction(SelectionAction action, {String? color}) async {
    final mark = _editing;
    if (mark != null) {
      setState(() => _editing = null);
      switch (action) {
        case SelectionAction.highlight:
          await _library.editMark(mark.id, color: color);
        case SelectionAction.note:
          final note = await askText(context, title: 'Note', initial: mark.note, lines: 4);
          if (note != null) await _library.editMark(mark.id, note: note.trim());
        case SelectionAction.remove:
          await _library.removeMark(mark.id);
        case SelectionAction.copy:
          await Clipboard.setData(ClipboardData(text: mark.quote));
        case SelectionAction.share:
          await SharePlus.instance.share(ShareParams(text: _quotation(mark.quote)));
        case SelectionAction.define || SelectionAction.listen:
          break;
      }
      return;
    }
    final selected = await _selected();
    if (selected == null || !mounted) return;
    final selection = _book.selection!;
    Future<Mark> save({String note = ''}) => _library.addMark(
      book: widget.book.id,
      color: color ?? 'straw',
      section: _book.sectionOf(selected.page),
      start: selected.start,
      end: selected.end,
      quote: selected.quote,
      note: note,
      chapterTitle: _chapterTitle(selected.page),
    );
    switch (action) {
      case SelectionAction.highlight:
        await save();
        _book.selection = null;
      case SelectionAction.note:
        final note = await askText(context, title: 'Note', lines: 4);
        if (note == null) return;
        await save(note: note.trim());
        _book.selection = null;
      case SelectionAction.copy:
        await Clipboard.setData(ClipboardData(text: selected.quote));
        _book.selection = null;
        if (mounted) showMessage(context, 'Copied');
      case SelectionAction.define:
        final found = await ref.read(platformFilesProvider).define(selected.quote);
        if (!found && mounted) showMessage(context, 'No dictionary app is installed on this device');
      case SelectionAction.share:
        await SharePlus.instance.share(ShareParams(text: _quotation(selected.quote)));
      case SelectionAction.listen:
        _book.selection = null;
        _showControls(false);
        await _speech.start(selection.ref, from: selection.start);
      case SelectionAction.remove:
        break;
    }
  }

  String _quotation(String quote) => '“$quote”\n\n${widget.book.title}${widget.book.author == null ? '' : ', ${widget.book.author}'}';

  Future<void> _showContents(BuildContext context) async {
    final target = await showContentsSheet(context, _book);
    if (target is Mark) {
      _showControls(false);
      await _goToMark(target);
    } else if (target is OutlineEntry) {
      _showControls(false);
      await _book.goTo((chapter: target.chapter, page: target.page));
    }
  }

  Future<void> _showSearch(BuildContext context) async {
    final theme = Theme.of(context);
    final hit = await Navigator.push(
      context,
      MaterialPageRoute<SearchHit>(
        builder: (_) => Theme(
          data: theme,
          child: SearchScreen(search: _search),
        ),
      ),
    );
    if (!mounted) return;
    if (hit == null) return;
    _showControls(false);
    await _book.goToPlace((section: hit.section, offset: hit.start, pictures: 0));
    _book.showSpotlight((section: hit.section, start: hit.start, end: hit.end));
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.pageDown || key == LogicalKeyboardKey.space) {
      _turn(1);
    } else if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.pageUp) {
      _turn(-1);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final style = ref.watch(readingStyleProvider);
    final marks = ref.watch(marksProvider(widget.book.id)).value ?? const <Mark>[];
    _measureScreen(context);
    _applyBrightness(style.brightness);
    final size = MediaQuery.sizeOf(context);
    if (_open && _failure == null) _configure(style, size, MediaQuery.devicePixelRatioOf(context));

    // The page keeps its old look until the new layout has been drawn.
    final shown = _book.ready ? _book.style : style;
    final colors = pageColors(shown.theme.paper, shown.theme.ink, shown.theme.second);
    final brightness = shown.theme.isDark ? Brightness.dark : Brightness.light;
    final bookmarked = _book.ready && _bookmarkHere(marks) != null;
    final busy = _book.selection != null || _editing != null;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemBars(brightness),
      child: Theme(
        data: buildTheme(brightness, colors),
        child: PopScope(
          canPop: !busy && !_speech.active,
          onPopInvokedWithResult: (popped, _) {
            if (popped) return;
            if (busy) {
              _book.selection = null;
              setState(() => _editing = null);
            } else {
              unawaited(_speech.stop());
            }
          },
          child: Focus(
            focusNode: _keys,
            autofocus: true,
            onKeyEvent: _key,
            child: Scaffold(
              // A shade off the paper, so that the edges of fixed pages show.
              backgroundColor: _book.ready && !_book.reflowable
                  ? Color.lerp(shown.theme.paper, shown.theme.ink, shown.theme.isDark ? 0.10 : 0.07)
                  : colors.ground,
              resizeToAvoidBottomInset: false,
              body: Builder(
                builder: (context) {
                  if (_failure case final failure?) {
                    return SafeArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GlyphButton(RubriumIcon.back, label: 'Back to library', onPressed: () => Navigator.pop(context)),
                          EmptyMessage(title: widget.book.title, body: failure.message),
                        ],
                      ),
                    );
                  }
                  if (!_book.ready) return const SizedBox.expand();
                  return Stack(
                    fit: StackFit.expand,
                    clipBehavior: Clip.hardEdge,
                    children: [
                      if (shown.flow == PageFlow.paged)
                        PagedView(
                          controller: _book,
                          marks: marks,
                          turner: _turner,
                          insets: _insets,
                          onTap: _tap,
                          footer: (page) => PageFooter(controller: _book, page: page, bottom: _insets.bottom, side: shown.margin + _sides(shown, size)),
                        )
                      else
                        ScrollingView(controller: _book, marks: marks, turner: _turner, insets: _insets, onTap: _tap),
                      PageRibbon(color: colors.ribbon, shown: bookmarked, top: _insets.top),
                      ReaderControls(
                        controller: _book,
                        title: widget.book.title,
                        shown: _controls && !busy && !_speech.active,
                        bookmarked: bookmarked,
                        onClose: () => Navigator.maybePop(context),
                        onBookmark: _toggleBookmark,
                        onSearch: () => _showSearch(context),
                        onContents: () => _showContents(context),
                        onAppearance: () {
                          _showControls(false);
                          showAppearanceSheet(context, reflowable: _book.reflowable, comic: _book.format.isComic);
                        },
                        onListen: _book.format.isComic
                            ? null
                            : () {
                                _showControls(false);
                                unawaited(_speech.start(_book.current));
                              },
                      ),
                      if (_speech.active)
                        SpeechBar(
                          speech: _speech,
                          onRate: (rate) {
                            ref.read(readingStyleProvider.notifier).update((s) => s.copyWith(speechRate: rate));
                            unawaited(_speech.setRate(rate));
                          },
                        ),
                      if (busy) SelectionBar(mark: _editing, dark: shown.theme.isDark, atTop: _selectionIsLow(size), onAction: _onSelectionAction),
                      if (_book.canGoBack && !busy && !_speech.active && !_controls)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: _insets.bottom + 2,
                          child: Center(
                            child: BackPill(onBack: _book.goBack, onDismiss: _book.forgetBack),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Keeps the selection bar from covering what is selected.
  bool _selectionIsLow(Size size) {
    final selection = _book.selection;
    final info = selection == null ? null : _book.infoNow(selection.ref);
    if (selection == null || info == null || info.text.length == 0) return false;
    final bottom = info.text.boxes[(selection.end - 1).clamp(0, info.text.length - 1) * 4 + 3];
    return bottom / _book.pageSize(selection.ref).height > 0.68;
  }
}
