import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'engine_tasks.dart';
import 'reader_controller.dart';
import 'sentences.dart';

/// Reads the book aloud, sentence by sentence, turning pages as it goes.
class SpeechController extends ChangeNotifier {
  SpeechController(this._book, {required this.rate, required this.onSentence, DateTime Function()? now}) : _now = now ?? DateTime.now;

  final ReaderController _book;
  final VoidCallback onSentence;
  final _tts = FlutterTts();
  double rate;

  bool active = false;
  bool playing = false;
  String? problem;

  PageRef? _page;
  PageInfo? _info;
  List<(int, int)> _sentences = const [];
  int _at = 0;
  int _run = 0;
  bool _configured = false;

  /// Android freezes an app that has lain under others for a while, and with it
  /// the reading. Hours later the app must not start talking by itself, so a gap
  /// in this pulse means: wait for the reader.
  static const _longestGap = Duration(seconds: 10);
  final DateTime Function() _now;
  late DateTime _alive;
  Timer? _pulse;
  bool get _wasFrozen => _now().difference(_alive) > _longestGap;

  void _startPulse() {
    _alive = _now();
    _pulse?.cancel();
    _pulse = Timer.periodic(const Duration(seconds: 1), (_) => _wasFrozen ? unawaited(pause()) : _alive = _now());
  }

  /// Starts on [page], at the sentence containing character [from].
  Future<void> start(PageRef page, {int from = 0}) async {
    active = true;
    problem = null;
    notifyListeners();
    if (!_configured) {
      _configured = true;
      await _tts.awaitSpeakCompletion(true);
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await _tts.setSharedInstance(true);
        await _tts.setIosAudioCategory(IosTextToSpeechAudioCategory.playback, const []);
      }
      final language = _book.book.language;
      if (language != null && await _tts.isLanguageAvailable(language) == true) await _tts.setLanguage(language);
    }
    if (!await _load(page)) return stop();
    final at = _sentences.indexWhere((s) => s.$2 > from);
    _at = at < 0 ? 0 : at;
    unawaited(_play());
  }

  Future<bool> _load(PageRef page) async {
    final info = await _book.info(page);
    if (info == null) return false;
    _page = page;
    _info = info;
    _sentences = splitSentences(info.text);
    return true;
  }

  /// The next page with text on it, skipping up to a chapter of pictures.
  Future<bool> _advance() async {
    for (var tries = 0; tries < 40; tries++) {
      final next = _book.refAfter(_page!);
      if (next == null || !await _load(next)) return false;
      if (_sentences.isNotEmpty) return true;
    }
    return false;
  }

  Future<void> _play() async {
    final run = ++_run;
    playing = true;
    _startPulse();
    notifyListeners();
    await _tts.setSpeechRate(rate);
    while (run == _run) {
      if (_wasFrozen) return pause();
      if (_at >= _sentences.length) {
        if (!await _advance()) {
          if (run == _run) {
            problem = _page == null || _info!.text.length == 0 ? 'There is no text to read aloud here.' : null;
            await stop();
          }
          return;
        }
        _at = 0;
        if (run != _run) return;
      }
      final page = _page!, info = _info!, sentence = _sentences[_at];
      if (_book.current != page) await _book.goTo(page, remember: false);
      _book.showSpotlight((section: _book.sectionOf(page), start: info.offsetAt(sentence.$1), end: info.offsetAt(sentence.$2)));
      onSentence();
      var text = info.text.substring(sentence.$1, sentence.$2);
      var continued = false;
      if (_at == _sentences.length - 1 && !endsSentence(info.text, sentence)) {
        // Speak a sentence that crosses the page break in one breath.
        final next = _book.refAfter(page);
        final after = next == null || next.chapter != page.chapter ? null : await _book.info(next);
        final head = after == null ? const <(int, int)>[] : splitSentences(after.text);
        if (head.isNotEmpty) {
          text = '$text ${after!.text.substring(head.first.$1, head.first.$2)}';
          continued = true;
        }
      }
      if (run != _run) return;
      final spoken = await _tts.speak(text.replaceAll('\n', ' '));
      if (run != _run) return;
      if (spoken != 1) {
        problem = 'This device has no voice installed for reading aloud.';
        await stop();
        return;
      }
      if (continued) {
        if (!await _advance()) return stop();
        _at = 1;
      } else {
        _at++;
      }
    }
  }

  Future<void> pause() async {
    _run++;
    _pulse?.cancel();
    playing = false;
    notifyListeners();
    await _tts.stop();
  }

  void resume() => unawaited(_play());

  Future<void> skip(int step) async {
    _run++;
    await _tts.stop();
    _at += step;
    if (_at < 0) {
      final previous = _book.refBefore(_page!);
      if (previous != null && await _load(previous)) _at = _sentences.length - 1;
      if (_at < 0) _at = 0;
    }
    await _play();
  }

  Future<void> setRate(double value) async {
    rate = value;
    notifyListeners();
    if (!playing) return;
    _run++;
    await _tts.stop();
    unawaited(_play());
  }

  Future<void> stop() async {
    _run++;
    _pulse?.cancel();
    active = playing = false;
    _book.showSpotlight(null);
    notifyListeners();
    await _tts.stop();
  }

  @override
  void dispose() {
    _run++;
    _pulse?.cancel();
    if (_configured) unawaited(_tts.stop());
    super.dispose();
  }
}
