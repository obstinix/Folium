import 'package:rubrium_engine/rubrium_engine.dart';

import '../library/library_repository.dart' show foldRune;
import 'engine_worker.dart';

/// Work sent to the engine isolate. These are top-level functions so that the
/// closures capture nothing but plain values.

typedef DocumentShape = ({bool reflowable, int chapters, int pages});

EngineTask<DocumentShape> describe() => (doc) => doc.isReflowable ? (reflowable: true, chapters: 0, pages: 0) : (reflowable: false, chapters: doc.chapterCount, pages: doc.pageCount(0));

/// Lays the book out again and finds the page that now holds [offset].
EngineTask<({int chapters, int chapter, int page, int count})> relayout(PageLayout layout, int chapter, int offset, int pictures) => (doc) {
      doc.layout(layout);
      final chapters = doc.chapterCount;
      final c = chapter.clamp(0, chapters - 1);
      final count = doc.pageCount(c);
      return (chapters: chapters, chapter: c, page: doc.pageForOffset(c, offset, pictures: pictures).clamp(0, count - 1), count: count);
    };

EngineTask<int> countPages(int chapter) => (doc) => doc.pageCount(chapter);
EngineTask<int> locate(int chapter, int offset, int pictures) => (doc) => doc.pageForOffset(chapter, offset, pictures: pictures);
EngineTask<(int, int)> startOf(int chapter, int page) => (doc) => (doc.pageStartOffset(chapter, page), doc.picturesAfter(chapter, page));
EngineTask<(int, int)> placeWithContent(int chapter, int page, double y) => (doc) => doc.placeWithContent(chapter, page, y);
EngineTask<List<OutlineEntry>> readOutline() => (doc) => doc.outline();
EngineTask<(double, double)> measure(int chapter, int page) => (doc) => doc.pageSize(chapter, page);

EngineTask<List<(double, double)>> measureAll(int from, int to) => (doc) => [for (var i = from; i < to; i++) doc.pageSize(0, i)];

EngineTask<RenderedPage> renderPage(int chapter, int page, double scale, int x, int y, int width, int height, int paper, int ink, bool tint) =>
    (doc) => doc.render(chapter, page, scale: scale, x: x, y: y, width: width, height: height, paper: paper, ink: ink, tint: tint);

/// The text of a page with everything needed to select, mark and link from it.
class PageInfo {
  PageInfo(this.text, this.start, this.links, {this.pictures = 0, this.picturesBefore = 0});
  final PageText text;

  /// Significant characters before this page within its section.
  final int start;
  final List<PageLink> links;

  /// Pages without text from here to the next text; 0 on a page of text.
  final int pictures;

  /// Pages without text directly before this one.
  final int picturesBefore;

  /// Offset of character [index] within the section.
  int offsetAt(int index) {
    var offset = start;
    for (var i = 0; i < index && i < text.length; i++) {
      if (PageText.isSignificant(text.codepoints[i])) offset++;
    }
    return offset;
  }

  /// Character range on this page covered by section offsets [from, to), or
  /// null when none of it is here.
  (int, int)? range(int from, int to) {
    var offset = start;
    int? first;
    var last = 0;
    for (var i = 0; i < text.length; i++) {
      if (!PageText.isSignificant(text.codepoints[i])) continue;
      if (offset >= from && offset < to) {
        first ??= i;
        last = i + 1;
      }
      offset++;
      if (offset >= to) break;
    }
    return first == null ? null : (first, last);
  }
}

EngineTask<PageInfo> readPage(int chapter, int page, {required bool offsets}) => (doc) => PageInfo(
      doc.text(chapter, page),
      offsets ? doc.pageStartOffset(chapter, page) : 0,
      doc.links(chapter, page),
      pictures: offsets ? doc.picturesAfter(chapter, page) : 0,
      picturesBefore: offsets && page > 0 ? doc.picturesAfter(chapter, page - 1) : 0,
    );

/// One search result. [before], [match] and [after] make up its snippet.
class SearchHit {
  const SearchHit({required this.section, required this.start, required this.end, required this.page, required this.before, required this.match, required this.after});
  final int section, start, end;

  /// Page within its chapter, for the layout the search ran against.
  final int page;
  final String before, match, after;
}

/// Searches pages [from, to) of a chapter. A match may cross line ends,
/// hyphenated breaks and page boundaries inside that range.
EngineTask<List<SearchHit>> searchPages(int chapter, int from, int to, String query, {required bool sectionIsPage}) => (doc) {
      final hits = <SearchHit>[];
      final needle = foldQuery(query);
      if (needle.isEmpty) return hits;
      final text = StringBuffer(), original = StringBuffer();
      final offsets = <int>[], pages = <int>[];
      var offset = sectionIsPage ? 0 : doc.pageStartOffset(chapter, from);

      void flush() {
        final folded = text.toString(), source = original.toString();
        for (var at = folded.indexOf(needle); at >= 0; at = folded.indexOf(needle, at + needle.length)) {
          final end = at + needle.length;
          var left = at - 48, right = end + 64;
          left = left <= 0 ? 0 : source.indexOf(' ', left) + 1;
          if (left > at) left = at;
          right = right >= source.length ? source.length : source.lastIndexOf(' ', right);
          if (right < end) right = end;
          hits.add(SearchHit(section: sectionIsPage ? pages[at] : chapter, start: offsets[at], end: offsets[end - 1] + 1, page: pages[at], before: source.substring(left, at), match: source.substring(at, end), after: source.substring(end, right)));
        }
        text.clear();
        original.clear();
        offsets.clear();
        pages.clear();
      }

      void add(int folded, int shown, int page) {
        // One UTF-16 unit per character keeps every index aligned.
        text.writeCharCode(folded > 0xFFFF ? 0xFFFD : folded);
        original.writeCharCode(shown > 0xFFFF ? 0xFFFD : shown);
        offsets.add(offset);
        pages.add(page);
      }

      var gap = true;
      for (var page = from; page < to; page++) {
        if (sectionIsPage) offset = 0;
        final chars = doc.text(chapter, page);
        for (var i = 0; i < chars.length; i++) {
          final c = chars.codepoints[i];
          final ends = chars.endsLine(i);
          if (PageText.isSignificant(c)) {
            add(foldRune(lowerCase(c)), c, page);
            offset++;
            gap = false;
          } else if (c == 0x2D || (c >= 0x2010 && c <= 0x2011)) {
            // Drop the hyphen of a word split across lines, keep "Croquet-Ground".
            if (ends && !chars.endsBlock(i) && i + 1 < chars.length && lowerCase(chars.codepoints[i + 1]) == chars.codepoints[i + 1]) continue;
            add(0x2D, 0x2D, page);
            gap = false;
            continue;
          } else if (c == 0xAD) {
            continue;
          }
          if ((ends || (!PageText.isSignificant(c) && c != 0x2D)) && !gap) {
            add(32, 32, page);
            gap = true;
          }
        }
        if (sectionIsPage) {
          flush();
          gap = true;
        }
      }
      flush();
      return hits;
    };

int lowerCase(int c) {
  if (c < 0x80) return c >= 0x41 && c <= 0x5A ? c + 32 : c;
  final lower = String.fromCharCode(c).toLowerCase();
  return lower.length == 1 ? lower.codeUnitAt(0) : c;
}

String foldQuery(String query) => String.fromCharCodes([for (final c in query.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ').runes) foldRune(c)]);
