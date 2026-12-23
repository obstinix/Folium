// Hand-written bindings for native/src/rubrium_engine.h.
import 'dart:ffi';

import 'package:ffi/ffi.dart';

final class FeDoc extends Opaque {}

final class FeChar extends Struct {
  @Int32()
  external int c;
  @Int32()
  external int flags;
  @Float()
  external double x0;
  @Float()
  external double y0;
  @Float()
  external double x1;
  @Float()
  external double y1;
}

final class FeProgress extends Struct {
  @Int32()
  external int done;
  @Int32()
  external int total;
  @Int32()
  external int cancel;
}

@Native<Pointer<Utf8> Function()>(symbol: 'fe_version')
external Pointer<Utf8> feVersion();
@Native<Void Function(Pointer<Utf8>)>(symbol: 'fe_set_font_dir')
external void feSetFontDir(Pointer<Utf8> dir);
@Native<Pointer<FeDoc> Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Int32>, Pointer<Utf8>, Int32)>(symbol: 'fe_open')
external Pointer<FeDoc> feOpen(Pointer<Utf8> path, Pointer<Utf8> kind, Pointer<Int32> status, Pointer<Utf8> message, int size);
@Native<Void Function(Pointer<FeDoc>)>(symbol: 'fe_close')
external void feClose(Pointer<FeDoc> doc);
@Native<Pointer<Utf8> Function(Pointer<FeDoc>)>(symbol: 'fe_last_error')
external Pointer<Utf8> feLastError(Pointer<FeDoc> doc);
@Native<Int32 Function(Pointer<FeDoc>)>(symbol: 'fe_needs_password')
external int feNeedsPassword(Pointer<FeDoc> doc);
@Native<Int32 Function(Pointer<FeDoc>, Pointer<Utf8>)>(symbol: 'fe_authenticate')
external int feAuthenticate(Pointer<FeDoc> doc, Pointer<Utf8> password);
@Native<Int32 Function(Pointer<FeDoc>)>(symbol: 'fe_is_reflowable')
external int feIsReflowable(Pointer<FeDoc> doc);
@Native<Int32 Function(Pointer<FeDoc>, Float, Float, Float, Int32, Pointer<Utf8>)>(symbol: 'fe_layout')
external int feLayout(Pointer<FeDoc> doc, double w, double h, double em, int publisherCss, Pointer<Utf8> css);
@Native<Int32 Function(Pointer<FeDoc>)>(symbol: 'fe_chapter_count')
external int feChapterCount(Pointer<FeDoc> doc);
@Native<Int32 Function(Pointer<FeDoc>, Int32)>(symbol: 'fe_page_count')
external int fePageCount(Pointer<FeDoc> doc, int chapter);
@Native<Int32 Function(Pointer<FeDoc>, Int32, Int32, Pointer<Float>, Pointer<Float>)>(symbol: 'fe_page_size')
external int fePageSize(Pointer<FeDoc> doc, int chapter, int page, Pointer<Float> w, Pointer<Float> h);
@Native<Int32 Function(Pointer<FeDoc>, Int32, Int32, Float, Int32, Int32, Int32, Int32, Uint32, Uint32, Int32, Pointer<Uint8>)>(symbol: 'fe_render')
external int feRender(Pointer<FeDoc> doc, int chapter, int page, double scale, int x, int y, int w, int h, int paper, int ink, int tint, Pointer<Uint8> rgba);
@Native<Int32 Function(Pointer<FeDoc>, Int32, Int32, Pointer<Pointer<FeChar>>)>(symbol: 'fe_page_text')
external int fePageText(Pointer<FeDoc> doc, int chapter, int page, Pointer<Pointer<FeChar>> out);
@Native<Int32 Function(Pointer<FeDoc>, Int32, Int32)>(symbol: 'fe_page_start_offset')
external int fePageStartOffset(Pointer<FeDoc> doc, int chapter, int page);
@Native<Int32 Function(Pointer<FeDoc>, Int32, Int32)>(symbol: 'fe_pictures_after')
external int fePicturesAfter(Pointer<FeDoc> doc, int chapter, int page);
@Native<Int32 Function(Pointer<FeDoc>, Int32, Int32, Int32)>(symbol: 'fe_page_for_offset')
external int fePageForOffset(Pointer<FeDoc> doc, int chapter, int offset, int pictures);
@Native<Int32 Function(Pointer<FeDoc>, Int32, Int32, Float)>(symbol: 'fe_page_with_content')
external int fePageWithContent(Pointer<FeDoc> doc, int chapter, int page, double y);
@Native<Int32 Function(Int32)>(symbol: 'fe_is_significant')
external int feIsSignificant(int codepoint);
@Native<Pointer<Utf8> Function(Pointer<FeDoc>)>(symbol: 'fe_outline_json')
external Pointer<Utf8> feOutlineJson(Pointer<FeDoc> doc);
@Native<Pointer<Utf8> Function(Pointer<FeDoc>, Int32, Int32)>(symbol: 'fe_links_json')
external Pointer<Utf8> feLinksJson(Pointer<FeDoc> doc, int chapter, int page);
@Native<Pointer<Utf8> Function(Pointer<FeDoc>)>(symbol: 'fe_metadata_json')
external Pointer<Utf8> feMetadataJson(Pointer<FeDoc> doc);
@Native<Void Function(Pointer<Void>)>(symbol: 'fe_free')
external void feFree(Pointer<Void> ptr);
@Native<Int32 Function(Pointer<FeDoc>, Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Pointer<FeProgress>)>(symbol: 'fe_convert_to_pdf')
external int feConvertToPdf(Pointer<FeDoc> doc, Pointer<Utf8> out, Pointer<Utf8> title, Pointer<Utf8> author, Pointer<FeProgress> progress);
@Native<Int32 Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Int32)>(symbol: 'fe_kindle_to_epub')
external int feKindleToEpub(Pointer<Utf8> input, Pointer<Utf8> output, Pointer<Utf8> message, int size);
@Native<Int32 Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<FeProgress>, Pointer<Utf8>, Int32)>(symbol: 'fe_rar_to_cbz')
external int feRarToCbz(Pointer<Utf8> input, Pointer<Utf8> output, Pointer<FeProgress> progress, Pointer<Utf8> message, int size);
