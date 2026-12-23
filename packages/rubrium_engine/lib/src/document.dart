import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'bindings.dart';
import 'types.dart';

String get engineVersion => feVersion().toDartString();

/// Folder with `Family-Regular.ttf` style files, offered to reflowable books.
void setEngineFontDirectory(String path) => using((arena) => feSetFontDir(path.toNativeUtf8(allocator: arena)));

/// A synchronous document handle. Use it off the UI isolate.
class EngineDocument {
  EngineDocument._(this._doc);

  factory EngineDocument.open(String path, String kind) => using((arena) {
        final status = arena<Int32>();
        final message = arena<Uint8>(256).cast<Utf8>();
        final doc = feOpen(path.toNativeUtf8(allocator: arena), kind.toNativeUtf8(allocator: arena), status, message, 256);
        if (doc == nullptr) throw EngineException.fromStatus(status.value, readText(message));
        return EngineDocument._(doc);
      });

  Pointer<FeDoc> _doc;

  bool get needsPassword => feNeedsPassword(_doc) != 0;
  bool authenticate(String password) => using((a) => feAuthenticate(_doc, password.toNativeUtf8(allocator: a)) != 0);
  bool get isReflowable => feIsReflowable(_doc) != 0;

  void layout(PageLayout layout) => using((arena) {
        _check(feLayout(_doc, layout.width, layout.height, layout.fontSize, layout.publisherStyles ? 1 : 0, layout.css.toNativeUtf8(allocator: arena)));
      });

  int get chapterCount => _count(feChapterCount(_doc));
  int pageCount(int chapter) => _count(fePageCount(_doc, chapter));

  (double, double) pageSize(int chapter, int page) => using((arena) {
        final w = arena<Float>(), h = arena<Float>();
        _check(fePageSize(_doc, chapter, page, w, h));
        return (w.value, h.value);
      });

  RenderedPage render(int chapter, int page, {required double scale, required int x, required int y, required int width, required int height, int paper = 0xFFFFFF, int ink = 0, bool tint = false}) {
    final size = width * height * 4;
    final buffer = malloc<Uint8>(size);
    try {
      _check(feRender(_doc, chapter, page, scale, x, y, width, height, paper, ink, tint ? 1 : 0, buffer));
      return RenderedPage(width, height, Uint8List.fromList(buffer.asTypedList(size)));
    } finally {
      malloc.free(buffer);
    }
  }

  PageText text(int chapter, int page) => using((arena) {
        final out = arena<Pointer<FeChar>>();
        final n = _count(fePageText(_doc, chapter, page, out));
        try {
          final words = out.value.cast<Int32>().asTypedList(n * 6);
          final floats = out.value.cast<Float>().asTypedList(n * 6);
          final codepoints = Int32List(n), flags = Int32List(n), boxes = Float32List(n * 4);
          for (var i = 0; i < n; i++) {
            codepoints[i] = words[i * 6];
            flags[i] = words[i * 6 + 1];
            for (var k = 0; k < 4; k++) {
              boxes[i * 4 + k] = floats[i * 6 + 2 + k];
            }
          }
          return PageText(codepoints, flags, boxes);
        } finally {
          feFree(out.value.cast());
        }
      });

  int pageStartOffset(int chapter, int page) => _count(fePageStartOffset(_doc, chapter, page));

  /// Pages without text from [page] up to the next text; 0 on a page of text.
  int picturesAfter(int chapter, int page) => _count(fePicturesAfter(_doc, chapter, page));

  /// The page holding the character at [offset], or the one [pictures] pages
  /// without text before it.
  int pageForOffset(int chapter, int offset, {int pictures = 0}) => _count(fePageForOffset(_doc, chapter, offset, pictures));

  List<OutlineEntry> outline() => [
        for (final item in _json(feOutlineJson(_doc)) as List)
          OutlineEntry(title: (item['title'] as String).trim(), level: item['level'] as int, chapter: item['chapter'] as int, page: item['page'] as int),
      ];

  /// Where the text or picture after height [y] of a page appears: usually
  /// that page, but a target may stand in the blank space before a new page or
  /// at the very end of a chapter.
  (int, int) placeWithContent(int chapter, int page, double y) {
    final found = fePageWithContent(_doc, chapter, page, y);
    if (found < pageCount(chapter)) return (chapter, found);
    return chapter + 1 < chapterCount ? (chapter + 1, 0) : (chapter, page);
  }

  List<PageLink> links(int chapter, int page) => [
        for (final item in _json(feLinksJson(_doc, chapter, page)) as List)
          PageLink(
            left: (item['rect'][0] as num).toDouble(),
            top: (item['rect'][1] as num).toDouble(),
            right: (item['rect'][2] as num).toDouble(),
            bottom: (item['rect'][3] as num).toDouble(),
            chapter: item['chapter'] as int,
            page: item['page'] as int,
            y: (item['y'] as num).toDouble(),
            uri: item['uri'] as String,
          ),
      ];

  Map<String, String> metadata() => (_json(feMetadataJson(_doc)) as Map).cast<String, String>();

  void convertToPdf(String output, {String title = '', String author = '', EngineProgress? progress}) => using((arena) {
        _check(feConvertToPdf(_doc, output.toNativeUtf8(allocator: arena), title.toNativeUtf8(allocator: arena), author.toNativeUtf8(allocator: arena), progress?.pointer ?? nullptr));
      });

  void close() {
    if (_doc == nullptr) return;
    feClose(_doc);
    _doc = nullptr;
  }

  Object? _json(Pointer<Utf8> pointer) {
    if (pointer == nullptr) throw EngineException(EngineFailure.generic, readText(feLastError(_doc)));
    try {
      return jsonDecode(readText(pointer));
    } finally {
      feFree(pointer.cast());
    }
  }

  void _check(int status) {
    if (status != 0) throw EngineException.fromStatus(status, readText(feLastError(_doc)));
  }

  int _count(int value) {
    if (value < 0) throw EngineException(EngineFailure.corrupt, readText(feLastError(_doc)));
    return value;
  }
}

/// Decodes text that may contain malformed UTF-8 from damaged files.
String readText(Pointer<Utf8> pointer) => utf8.decode(pointer.cast<Uint8>().asTypedList(pointer.length), allowMalformed: true);
