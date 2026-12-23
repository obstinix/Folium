import 'package:rubrium_engine/rubrium_engine.dart';

/// Splits a page into sentences for reading aloud, as character ranges.
/// The last range may be the start of a sentence that ends on the next page;
/// [endsSentence] tells.
List<(int, int)> splitSentences(PageText text) {
  final out = <(int, int)>[];
  var start = 0;
  void add(int end) {
    var from = start, to = end;
    while (from < to && !PageText.isSignificant(text.codepoints[from])) {
      from++;
    }
    while (to > from && !PageText.isSignificant(text.codepoints[to - 1]) && text.codepoints[to - 1] != 0x2D && text.codepoints[to - 1] != 0xAD) {
      to--;
    }
    if (to > from) out.add((from, to));
    start = end;
  }

  for (var i = 0; i < text.length; i++) {
    if (_terminal.contains(text.codepoints[i])) {
      var end = i + 1;
      while (end < text.length && (_terminal.contains(text.codepoints[end]) || _closing.contains(text.codepoints[end])) && !text.endsLine(end - 1)) {
        end++;
      }
      final wide = text.codepoints[i] >= 0x3000;
      final gap = wide || end >= text.length || text.endsLine(end - 1) || text.codepoints[end] <= 32 || text.codepoints[end] == 0xA0;
      if (gap && !(text.codepoints[i] == 0x2E && _abbreviated(text, i))) {
        add(end);
        i = end - 1;
        continue;
      }
    }
    // Headings and other blocks end without a full stop; a paragraph that runs
    // on to the next page ends in lower case or a comma.
    if (text.endsBlock(i) && i < text.length - 1) add(i + 1);
  }
  add(text.length);
  return out;
}

bool endsSentence(PageText text, (int, int) range) {
  for (var i = range.$2 - 1; i >= range.$1; i--) {
    if (_closing.contains(text.codepoints[i])) continue;
    return _terminal.contains(text.codepoints[i]);
  }
  return true;
}

const _terminal = {0x2E, 0x21, 0x3F, 0x2026, 0x3002, 0xFF01, 0xFF1F, 0x0964};
const _closing = {0x22, 0x27, 0x2019, 0x201D, 0x29, 0x5D, 0xBB, 0x300D};
const _short = {
  'mr',
  'mrs',
  'ms',
  'dr',
  'st',
  'prof',
  'rev',
  'hon',
  'capt',
  'col',
  'gen',
  'lt',
  'sgt',
  'jr',
  'sr',
  'vs',
  'etc',
  'no',
  'vol',
  'fig',
  'eg',
  'ie',
  'cf',
};

/// True for "Mr." and for initials such as "J." in "J. Smith".
bool _abbreviated(PageText text, int dot) {
  var start = dot;
  while (start > 0) {
    final c = text.codepoints[start - 1] | 0x20;
    if (c < 0x61 || c > 0x7A) break;
    start--;
  }
  if (dot - start == 1) return text.codepoints[start] < 0x61 && text.codepoints[start] != 0x49;
  return dot - start <= 4 && _short.contains(String.fromCharCodes(text.codepoints.sublist(start, dot)).toLowerCase());
}
