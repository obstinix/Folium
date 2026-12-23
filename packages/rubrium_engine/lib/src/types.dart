import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'bindings.dart';

enum EngineFailure { generic, corrupt, unsupported, drm, password, cancelled, io, empty, tooLarge }

class EngineException implements Exception {
  const EngineException(this.failure, [this.detail = '']);

  factory EngineException.fromStatus(int status, String detail) =>
      EngineException(EngineFailure.values[(status - 1).clamp(0, EngineFailure.values.length - 1)], detail);

  final EngineFailure failure;
  final String detail;

  @override
  String toString() => 'EngineException(${failure.name}${detail.isEmpty ? '' : ': $detail'})';
}

/// How a reflowable book is laid out. Sizes are in logical points.
class PageLayout {
  const PageLayout({
    required this.width,
    required this.height,
    required this.fontSize,
    this.publisherStyles = true,
    this.css = '',
    this.topMargin = 0,
  });

  final double width;
  final double height;
  final double fontSize;
  final bool publisherStyles;
  final String css;

  /// The top page margin set in [css], for finding heights within a page.
  final double topMargin;

  @override
  bool operator ==(Object other) =>
      other is PageLayout &&
      other.width == width &&
      other.height == height &&
      other.fontSize == fontSize &&
      other.publisherStyles == publisherStyles &&
      other.css == css;

  @override
  int get hashCode => Object.hash(width, height, fontSize, publisherStyles, css);
}

class RenderedPage {
  const RenderedPage(this.width, this.height, this.rgba);
  final int width;
  final int height;
  final Uint8List rgba;

  /// Rows from the top until only the background remains.
  int inkHeight() {
    final pixels = rgba.buffer.asUint32List(rgba.offsetInBytes, width * height);
    final background = pixels.last;
    var i = pixels.length - 1;
    while (i >= 0 && pixels[i] == background) {
      i--;
    }
    return i < 0 ? 0 : i ~/ width + 1;
  }
}

class OutlineEntry {
  const OutlineEntry({required this.title, required this.level, required this.chapter, required this.page});
  final String title;
  final int level;

  /// -1 when the entry has no destination inside the document.
  final int chapter;
  final int page;
}

class PageLink {
  const PageLink({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    required this.chapter,
    required this.page,
    required this.y,
    required this.uri,
  });
  final double left, top, right, bottom;
  final int chapter;
  final int page;

  /// Height of the target within its page, not counting the page's margin.
  final double y;

  /// Non-empty for links that leave the document.
  final String uri;
}

/// Characters of one page with their boxes, in reading order.
class PageText {
  PageText(this.codepoints, this.flags, this.boxes, {this.marksSplits = false});

  static const lineEnd = 1;
  static const blockEnd = 2;
  static const rightToLeft = 4;

  final Int32List codepoints;
  final Int32List flags;

  /// Four values per character: left, top, right, bottom.
  final Float32List boxes;

  /// Whether words split by the layout have a soft hyphen, as in reflowable
  /// books. A plain hyphen at the end of a line then belongs to the word.
  final bool marksSplits;

  int get length => codepoints.length;
  bool endsLine(int i) => flags[i] & lineEnd != 0;
  bool endsBlock(int i) => flags[i] & blockEnd != 0;

  /// Mirrors fe_is_significant in the native engine.
  static bool isSignificant(int c) {
    if (c <= 32 || c == 0x2D || c == 0xA0 || c == 0xAD || c == 0xFEFF || c == 0xFFFD) return false;
    if (c >= 0x2000 && c <= 0x2011) return false;
    return !(c == 0x2028 || c == 0x2029 || c == 0x202F || c == 0x205F || c == 0x3000);
  }

  /// Plain text of [start, end), joining lines and words split by a hyphen.
  String substring(int start, int end) {
    final out = StringBuffer();
    for (var i = start; i < end; i++) {
      final c = codepoints[i];
      final last = i + 1 >= end;
      if (endsLine(i) && !last) {
        if (c == 0xAD || (c == 0x2D && !endsBlock(i) && i > start && _isLetter(codepoints[i - 1]))) {
          if (c == 0x2D && (marksSplits || !_isLower(codepoints[i + 1]))) out.writeCharCode(c);
          continue;
        }
        if (c != 0) out.writeCharCode(c);
        out.write(endsBlock(i) ? '\n' : (c == 32 ? '' : ' '));
      } else if (c != 0 && c != 0xAD) {
        out.writeCharCode(c);
      }
    }
    return out.toString();
  }

  static bool _isLetter(int c) => (c >= 0x41 && c <= 0x5A) || (c >= 0x61 && c <= 0x7A) || c > 0xBF;
  static bool _isLower(int c) => (c >= 0x61 && c <= 0x7A) || c > 0xDF;
}

/// Progress shared between isolates through native memory.
class EngineProgress {
  EngineProgress() : _pointer = calloc<FeProgress>();
  EngineProgress.fromAddress(int address) : _pointer = Pointer.fromAddress(address);

  final Pointer<FeProgress> _pointer;

  int get address => _pointer.address;
  Pointer<FeProgress> get pointer => _pointer;
  int get done => _pointer.ref.done;
  int get total => _pointer.ref.total;
  void cancel() => _pointer.ref.cancel = 1;

  /// Only call once no native work uses this progress any more.
  void dispose() => calloc.free(_pointer);
}
