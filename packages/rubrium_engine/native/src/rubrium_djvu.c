// Presents a DjVu file as a MuPDF document, so that rendering, text selection,
// search and PDF export share one code path with every other format.
// SPDX-License-Identifier: AGPL-3.0-or-later
#include "rubrium_djvu.h"

#include <math.h>
#include <stdint.h>
#include <string.h>
#include <time.h>
#if defined(_WIN32)
#include <windows.h>
#endif

#include "libdjvu/ddjvuapi.h"
#include "libdjvu/miniexp.h"

typedef struct {
  fz_document super;
  ddjvu_context_t *dctx;
  ddjvu_document_t *ddoc;
  int page_count;
  int full_resolution;
  int silent;  // some detail never came
} djvu_doc;

typedef struct {
  fz_page super;
  int number;
  int width, height, dpi;
} djvu_page;

// The decoder works on threads of its own and reports through messages. For some
// damaged files the answer never comes: it falls silent, or repeats an error for
// ever. So waiting has an end, soon for things a book can do without, late for its
// pages, which may take their time.
enum { EXTRAS_MS = 5000, PAGES_MS = 60000 };

typedef struct {
  int64_t waited, last;
} patience;

static int64_t now_ms(void) {
#if defined(_WIN32)
  return (int64_t)GetTickCount64();
#else
  struct timespec t;
  clock_gettime(CLOCK_MONOTONIC, &t);
  return (int64_t)t.tv_sec * 1000 + t.tv_nsec / 1000000;
#endif
}

static void nap(void) {
#if defined(_WIN32)
  Sleep(1);
#else
  struct timespec t = {0, 1000000};
  nanosleep(&t, NULL);
#endif
}

// Takes the next messages. Returns 0 once waiting has taken `limit` in all.
static int pump(djvu_doc *doc, patience *p, int limit) {
  for (;;) {
    int64_t now = now_ms();
    // A long gap means that the system had frozen the app, decoder included.
    if (p->last) p->waited += now - p->last < 100 ? now - p->last : 100;
    p->last = now;
    if (p->waited >= limit) return 0;
    if (ddjvu_message_peek(doc->dctx)) break;
    nap();
  }
  while (ddjvu_message_peek(doc->dctx)) ddjvu_message_pop(doc->dctx);
  return 1;
}

// For details, contents and text. If one of them does not come, the others get less time.
static int wait_for_extras(djvu_doc *doc, patience *p) {
  if (pump(doc, p, doc->silent ? 500 : EXTRAS_MS)) return 1;
  doc->silent = 1;
  return 0;
}

static void wait_for_page(fz_context *ctx, djvu_doc *doc, patience *p) {
  if (!pump(doc, p, PAGES_MS)) fz_throw(ctx, FZ_ERROR_FORMAT, "the DjVu decoder does not answer");
}

static void djvu_drop_document(fz_context *ctx, fz_document *doc_) {
  djvu_doc *doc = (djvu_doc *)doc_;
  if (doc->ddoc) ddjvu_document_release(doc->ddoc);
  if (doc->dctx) ddjvu_context_release(doc->dctx);
}

static int djvu_count_pages(fz_context *ctx, fz_document *doc_, int chapter) {
  return ((djvu_doc *)doc_)->page_count;
}

static int djvu_lookup_metadata(fz_context *ctx, fz_document *doc_, const char *key, char *buf, size_t size) {
  djvu_doc *doc = (djvu_doc *)doc_;
  if (!strcmp(key, FZ_META_FORMAT)) return 1 + (int)fz_strlcpy(buf, "DjVu", size);
  const char *want = NULL;
  if (!strcmp(key, FZ_META_INFO_TITLE)) want = "title";
  if (!strcmp(key, FZ_META_INFO_AUTHOR)) want = "author";
  if (!want) return -1;
  int result = -1;
  miniexp_t anno;
  patience p = {0};
  // This list, unlike the others, is not protected from the garbage collector,
  // which another document may start on its thread.
  minilisp_acquire_gc_lock(miniexp_nil);
  while ((anno = ddjvu_document_get_anno(doc->ddoc, 1)) == miniexp_dummy && wait_for_extras(doc, &p)) {}
  if (miniexp_consp(anno)) {
    miniexp_t *keys = ddjvu_anno_get_metadata_keys(anno);
    for (int i = 0; keys && keys[i]; i++) {
      const char *name = miniexp_to_name(keys[i]);
      if (name && !fz_strcasecmp(name, want)) {
        const char *value = ddjvu_anno_get_metadata(anno, keys[i]);
        if (value) result = 1 + (int)fz_strlcpy(buf, value, size);
      }
    }
    free(keys);
    ddjvu_miniexp_release(doc->ddoc, anno);
  }
  minilisp_release_gc_lock(miniexp_nil);
  return result;
}

static fz_outline *read_outline(fz_context *ctx, djvu_doc *doc, miniexp_t list, int depth) {
  fz_outline *head = NULL, **tail = &head;
  if (depth > 32) return NULL;
  fz_var(head);
  fz_try(ctx) {
    for (; miniexp_consp(list); list = miniexp_cdr(list)) {
      miniexp_t item = miniexp_car(list);
      if (!miniexp_consp(item) || !miniexp_stringp(miniexp_car(item))) continue;
      const char *title = miniexp_to_str(miniexp_car(item));
      miniexp_t rest = miniexp_cdr(item);
      const char *url = miniexp_consp(rest) && miniexp_stringp(miniexp_car(rest)) ? miniexp_to_str(miniexp_car(rest)) : NULL;
      int target = -1;
      if (url && url[0] == '#') target = ddjvu_document_search_pageno(doc->ddoc, url + 1);
      fz_outline *node = fz_new_outline(ctx);
      *tail = node;
      tail = &node->next;
      node->title = fz_strdup(ctx, title);
      node->page = fz_make_location(target >= 0 ? 0 : -1, target);
      if (target >= 0) node->uri = fz_asprintf(ctx, "#page=%d", target + 1);
      if (miniexp_consp(rest)) node->down = read_outline(ctx, doc, miniexp_cdr(rest), depth + 1);
    }
  }
  fz_catch(ctx) {
    fz_drop_outline(ctx, head);
    fz_rethrow(ctx);
  }
  return head;
}

static fz_outline *djvu_load_outline(fz_context *ctx, fz_document *doc_) {
  djvu_doc *doc = (djvu_doc *)doc_;
  miniexp_t exp;
  patience p = {0};
  fz_outline *outline = NULL;
  while ((exp = ddjvu_document_get_outline(doc->ddoc)) == miniexp_dummy && wait_for_extras(doc, &p)) {}
  if (!miniexp_consp(exp)) return NULL;
  fz_try(ctx) outline = read_outline(ctx, doc, miniexp_cdr(exp), 0);
  fz_always(ctx) ddjvu_miniexp_release(doc->ddoc, exp);
  fz_catch(ctx) fz_rethrow(ctx);
  return outline;
}

static fz_link_dest djvu_resolve_link_dest(fz_context *ctx, fz_document *doc_, const char *uri) {
  int page = 0;
  if (uri && !strncmp(uri, "#page=", 6)) page = fz_atoi(uri + 6) - 1;
  return fz_make_link_dest_xyz(0, page, 0, 0, 0);
}

static fz_rect djvu_bound_page(fz_context *ctx, fz_page *page_, fz_box_type box) {
  djvu_page *page = (djvu_page *)page_;
  return fz_make_rect(0, 0, page->width * 72.0f / page->dpi, page->height * 72.0f / page->dpi);
}

// A few bytes can claim a page of 65535 by 65535 dots. Such a page is decoded
// at a lower resolution; ordinary ones, even posters, stay below the limits.
#define COLOUR_LIMIT 64e6
#define BITONAL_LIMIT 160e6

static void limit_size(int *w, int *h, double limit) {
  double dots = (double)*w * *h;
  if (dots <= limit) return;
  double scale = sqrt(limit / dots);
  *w = fz_maxi(1, (int)(*w * scale));
  *h = fz_maxi(1, (int)(*h * scale));
}

static fz_image *render_image(fz_context *ctx, djvu_doc *doc, djvu_page *page, int w, int h) {
  ddjvu_page_t *dpage = ddjvu_page_create_by_pageno(doc->ddoc, page->number);
  ddjvu_format_t *format = NULL;
  fz_buffer *buffer = NULL;
  fz_pixmap *pix = NULL;
  fz_image *image = NULL;
  fz_compressed_buffer *cbuf = NULL;
  patience p = {0};
  if (!dpage) fz_throw(ctx, FZ_ERROR_FORMAT, "cannot decode DjVu page");
  fz_var(format);
  fz_var(buffer);
  fz_var(pix);
  fz_var(image);
  fz_var(cbuf);
  fz_try(ctx) {
    while (!ddjvu_page_decoding_done(dpage)) wait_for_page(ctx, doc, &p);
    if (ddjvu_page_decoding_error(dpage)) fz_throw(ctx, FZ_ERROR_FORMAT, "DjVu page %d is damaged", page->number + 1);
    int bitonal = doc->full_resolution && ddjvu_page_get_type(dpage) == DDJVU_PAGETYPE_BITONAL;
    limit_size(&w, &h, bitonal ? BITONAL_LIMIT : COLOUR_LIMIT);
    ddjvu_rect_t rect = {0, 0, (unsigned)w, (unsigned)h};
    if (bitonal) {
      size_t stride = (size_t)(w + 7) / 8;
      size_t size = stride * h;
      format = ddjvu_format_create(DDJVU_FORMAT_MSBTOLSB, 0, NULL);
      ddjvu_format_set_row_order(format, 1);
      cbuf = fz_new_compressed_buffer(ctx);
      cbuf->buffer = fz_new_buffer(ctx, size);
      memset(cbuf->buffer->data, 0, size);
      cbuf->buffer->len = size;
      cbuf->params.type = FZ_IMAGE_RAW;
      ddjvu_page_render(dpage, DDJVU_RENDER_BLACK, &rect, &rect, format, (unsigned long)stride, (char *)cbuf->buffer->data);
      static const float decode[2] = {1, 0};
      fz_compressed_buffer *owned = cbuf;
      cbuf = NULL;
      image = fz_new_image_from_compressed_buffer(ctx, w, h, 1, fz_device_gray(ctx), page->dpi, page->dpi, 0, 0, decode, NULL, owned, NULL);
    } else {
      pix = fz_new_pixmap(ctx, fz_device_rgb(ctx), w, h, NULL, 0);
      fz_clear_pixmap_with_value(ctx, pix, 255);
      format = ddjvu_format_create(DDJVU_FORMAT_RGB24, 0, NULL);
      ddjvu_format_set_row_order(format, 1);
      ddjvu_page_render(dpage, DDJVU_RENDER_COLOR, &rect, &rect, format, pix->stride, (char *)pix->samples);
      if (doc->full_resolution) {
        buffer = fz_new_buffer_from_pixmap_as_jpeg(ctx, pix, fz_default_color_params, 88, 0);
        image = fz_new_image_from_buffer(ctx, buffer);
      } else {
        image = fz_new_image_from_pixmap(ctx, pix, NULL);
      }
    }
  }
  fz_always(ctx) {
    if (format) ddjvu_format_release(format);
    ddjvu_page_release(dpage);
    fz_drop_buffer(ctx, buffer);
    fz_drop_pixmap(ctx, pix);
    fz_drop_compressed_buffer(ctx, cbuf);
  }
  fz_catch(ctx) fz_rethrow(ctx);
  return image;
}

static void add_word(fz_context *ctx, djvu_page *page, fz_text *text, fz_font *font, miniexp_t exp, const char *s) {
  float scale = 72.0f / page->dpi;
  float x0 = miniexp_to_int(miniexp_nth(1, exp)) * scale;
  float y0 = (page->height - miniexp_to_int(miniexp_nth(2, exp))) * scale;
  float x1 = miniexp_to_int(miniexp_nth(3, exp)) * scale;
  float y1 = (page->height - miniexp_to_int(miniexp_nth(4, exp))) * scale;
  float height = y0 - y1, width = x1 - x0, advance = 0;
  int c;
  if (height <= 0 || width <= 0) return;
  for (const char *p = s; *p;) {
    p += fz_chartorune(&c, p);
    float a = fz_advance_glyph(ctx, font, fz_encode_character(ctx, font, c), 0);
    advance += a > 0 ? a : 0.5f;
  }
  if (advance <= 0) return;
  float sx = width / advance, x = x0;
  for (const char *p = s; *p;) {
    p += fz_chartorune(&c, p);
    int gid = fz_encode_character(ctx, font, c);
    float a = fz_advance_glyph(ctx, font, gid, 0);
    if (a <= 0) a = 0.5f;
    fz_show_glyph(ctx, text, font, fz_make_matrix(sx, 0, 0, -height, x, y0 - height * 0.2f), gid, c, 0, 0, FZ_BIDI_LTR, FZ_LANG_UNSET);
    x += a * sx;
  }
}

static void add_text(fz_context *ctx, djvu_page *page, fz_text *text, fz_font *font, miniexp_t exp, int depth) {
  if (depth > 16 || !miniexp_consp(exp) || miniexp_length(exp) < 6) return;
  miniexp_t rest = exp;
  for (int i = 0; i < 5; i++) rest = miniexp_cdr(rest);
  for (; miniexp_consp(rest); rest = miniexp_cdr(rest)) {
    miniexp_t child = miniexp_car(rest);
    if (miniexp_stringp(child))
      add_word(ctx, page, text, font, exp, miniexp_to_str(child));
    else
      add_text(ctx, page, text, font, child, depth + 1);
  }
}

static void run_text_layer(fz_context *ctx, djvu_doc *doc, djvu_page *page, fz_device *dev, fz_matrix ctm) {
  miniexp_t exp;
  patience p = {0};
  fz_text *text = NULL;
  fz_font *font = NULL;
  while ((exp = ddjvu_document_get_pagetext(doc->ddoc, page->number, "word")) == miniexp_dummy && wait_for_extras(doc, &p)) {}
  if (!miniexp_consp(exp)) return;
  fz_var(text);
  fz_var(font);
  fz_try(ctx) {
    font = fz_new_base14_font(ctx, "Helvetica");
    text = fz_new_text(ctx);
    add_text(ctx, page, text, font, exp, 0);
    fz_ignore_text(ctx, dev, text, ctm);
  }
  fz_always(ctx) {
    fz_drop_text(ctx, text);
    fz_drop_font(ctx, font);
    ddjvu_miniexp_release(doc->ddoc, exp);
  }
  fz_catch(ctx) fz_rethrow(ctx);
}

static void djvu_run_page(fz_context *ctx, fz_page *page_, fz_device *dev, fz_matrix ctm, fz_cookie *cookie) {
  djvu_page *page = (djvu_page *)page_;
  djvu_doc *doc = (djvu_doc *)page_->doc;
  if (!(dev->hints & FZ_DONT_DECODE_IMAGES)) {
    fz_rect bounds = djvu_bound_page(ctx, page_, FZ_CROP_BOX);
    int w = page->width, h = page->height;
    if (!doc->full_resolution) {
      float ratio = fz_matrix_expansion(ctm) * 72.0f / page->dpi;
      if (ratio < 1) {
        w = fz_maxi(1, (int)ceilf(w * ratio));
        h = fz_maxi(1, (int)ceilf(h * ratio));
      }
    }
    fz_image *image = render_image(ctx, doc, page, w, h);
    fz_try(ctx) fz_fill_image(ctx, dev, image, fz_pre_scale(ctm, bounds.x1, bounds.y1), 1, fz_default_color_params);
    fz_always(ctx) fz_drop_image(ctx, image);
    fz_catch(ctx) fz_rethrow(ctx);
  }
  run_text_layer(ctx, doc, page, dev, ctm);
}

static fz_page *djvu_load_page(fz_context *ctx, fz_document *doc_, int chapter, int number) {
  djvu_doc *doc = (djvu_doc *)doc_;
  ddjvu_pageinfo_t info;
  ddjvu_status_t status;
  patience p = {0};
  if (number < 0 || number >= doc->page_count) fz_throw(ctx, FZ_ERROR_ARGUMENT, "page out of range");
  while ((status = ddjvu_document_get_pageinfo(doc->ddoc, number, &info)) < DDJVU_JOB_OK) wait_for_page(ctx, doc, &p);
  if (status != DDJVU_JOB_OK || info.width <= 0 || info.height <= 0) fz_throw(ctx, FZ_ERROR_FORMAT, "DjVu page %d is damaged", number + 1);
  djvu_page *page = fz_new_derived_page(ctx, djvu_page, doc_);
  page->super.bound_page = djvu_bound_page;
  page->super.run_page_contents = djvu_run_page;
  page->number = number;
  page->width = info.width;
  page->height = info.height;
  page->dpi = info.dpi > 0 ? info.dpi : 300;
  return &page->super;
}

fz_document *rubrium_djvu_open(fz_context *ctx, const char *path) {
  djvu_doc *doc = fz_new_derived_document(ctx, djvu_doc);
  doc->super.drop_document = djvu_drop_document;
  doc->super.count_pages = djvu_count_pages;
  doc->super.load_page = djvu_load_page;
  doc->super.load_outline = djvu_load_outline;
  doc->super.lookup_metadata = djvu_lookup_metadata;
  doc->super.resolve_link_dest = djvu_resolve_link_dest;
  patience p = {0};
  fz_try(ctx) {
    doc->dctx = ddjvu_context_create("rubrium");
    if (!doc->dctx) fz_throw(ctx, FZ_ERROR_LIBRARY, "cannot start the DjVu decoder");
    ddjvu_cache_set_size(doc->dctx, 32 << 20);
    doc->ddoc = ddjvu_document_create_by_filename_utf8(doc->dctx, path, 1);
    if (!doc->ddoc) fz_throw(ctx, FZ_ERROR_FORMAT, "not a DjVu document");
    while (!ddjvu_document_decoding_done(doc->ddoc)) wait_for_page(ctx, doc, &p);
    if (ddjvu_document_decoding_error(doc->ddoc)) fz_throw(ctx, FZ_ERROR_FORMAT, "not a readable DjVu document");
    // Only an index: the pages are in other files, which are not here.
    ddjvu_document_type_t type = ddjvu_document_get_type(doc->ddoc);
    if (type == DDJVU_DOCTYPE_INDIRECT || type == DDJVU_DOCTYPE_OLD_INDEXED) fz_throw(ctx, FZ_ERROR_UNSUPPORTED, "a DjVu document in several files");
    doc->page_count = ddjvu_document_get_pagenum(doc->ddoc);
  }
  fz_catch(ctx) {
    fz_drop_document(ctx, &doc->super);
    fz_rethrow(ctx);
  }
  return &doc->super;
}

void rubrium_djvu_set_full_resolution(fz_document *doc, int enabled) {
  if (doc->drop_document == djvu_drop_document) ((djvu_doc *)doc)->full_resolution = enabled;
}
