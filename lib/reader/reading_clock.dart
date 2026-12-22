/// Counts time actually spent reading. Each sign of life adds the time since
/// the last one, up to a limit, so a phone left open does not inflate it.
class ReadingClock {
  ReadingClock({DateTime Function()? now}) : _now = now ?? DateTime.now {
    startedAt = _last = _now();
  }

  static const longestPause = Duration(minutes: 3);

  final DateTime Function() _now;
  late DateTime startedAt;
  late DateTime _last;
  Duration _read = Duration.zero;
  bool _running = true;

  Duration get read => _read;

  void touch() {
    final now = _now();
    if (_running) {
      final gap = now.difference(_last);
      if (!gap.isNegative) _read += gap > longestPause ? longestPause : gap;
    }
    _running = true;
    _last = now;
  }

  /// Ends the session and starts a new one with the next [touch].
  ({DateTime startedAt, int seconds}) stop() {
    if (_running) touch();
    _running = false;
    final session = (startedAt: startedAt, seconds: _read.inSeconds);
    _read = Duration.zero;
    return session;
  }

  void resume() {
    if (_running) return;
    startedAt = _last = _now();
    _running = true;
  }
}
