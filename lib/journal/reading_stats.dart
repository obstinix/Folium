import '../storage/database.dart';

/// Reading time per day and per week, worked out from recorded sessions.
class ReadingStats {
  ReadingStats(List<ReadingSession> sessions, {DateTime? now}) : today = dayOf(now ?? DateTime.now()) {
    for (final s in sessions) {
      final day = dayOf(s.startedAt.toLocal());
      byDay[day] = (byDay[day] ?? 0) + s.seconds;
      final books = byDayAndBook.putIfAbsent(day, () => {});
      final (seconds, pages) = books[s.book] ?? (0, 0);
      books[s.book] = (seconds + s.seconds, pages + s.pages);
      total += s.seconds;
      pagesTurned += s.pages;
    }
  }

  final DateTime today;
  final byDay = <DateTime, int>{};
  final byDayAndBook = <DateTime, Map<String, (int seconds, int pages)>>{};
  int total = 0;
  int pagesTurned = 0;

  /// The last seven days, oldest first.
  List<(DateTime, int)> get week => [
        for (var i = 6; i >= 0; i--)
          (DateTime(today.year, today.month, today.day - i), byDay[DateTime(today.year, today.month, today.day - i)] ?? 0),
      ];

  int get weekTotal => week.fold(0, (sum, d) => sum + d.$2);

  /// Days with reading, latest first.
  List<DateTime> get days => byDay.keys.toList()..sort((a, b) => b.compareTo(a));

  static DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);
}
