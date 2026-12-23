// SPDX-License-Identifier: AGPL-3.0-or-later
#include "rubrium_engine.h"

#include <math.h>
#include <stdlib.h>
#include <string.h>

#include "rubrium_context.h"
#include "rubrium_djvu.h"
#include "mupdf/fitz.h"
#include "mupdf/pdf.h"

#define STORE_LIMIT (96u << 20)
// More pages than any book has, even in huge type. A few words of CSS can claim billions.
#define MAX_PAGES 1000000

struct fe_doc {
  rubrium_memory memory;
  fz_context *ctx;
  fz_document *doc;
  int is_djvu;
  int chapters;
  int **starts;  // per chapter: offset at each page start, plus the total
  int *starts_pages;
  char error[256];
};

static char font_dir[1024];
static volatile int font_dir_changes;

const char *fe_version(void) { return "rubrium-engine 1.0 / MuPDF " FZ_VERSION; }

void fe_set_font_dir(const char *dir) {
  if (!dir) dir = "";
  if (!strcmp(font_dir, dir)) return;
  fz_strlcpy(font_dir, dir, sizeof font_dir);
  font_dir_changes++;
}

// Books often name a font that is not there, with "serif" as the alternative.
// They then get the app's own reading font, not MuPDF's, which looks different and
// takes many times longer to lay out.
#define SERIF "Literata"

static fz_font *load_font(fz_context *ctx, const char *name, int bold, int italic, int exact) {
  static const char *extensions[] = {"ttf", "otf"};
  char file[1400];
  const char *style = bold ? (italic ? "BoldItalic" : "Bold") : (italic ? "Italic" : "Regular");
  if (exact || !font_dir[0] || strpbrk(name, "/\\:")) return NULL;
  if (!strcmp(name, "serif")) name = SERIF;
  // MuPDF asks again for every paragraph. The last names not found are remembered.
  static _Thread_local char missing[4][64];
  static _Thread_local unsigned next;
  static _Thread_local int seen;
  if (seen != font_dir_changes) {
    memset(missing, 0, sizeof missing);
    seen = font_dir_changes;
  }
  for (int i = 0; i < 4; i++)
    if (missing[i][0] && !strcmp(name, missing[i])) return NULL;
  for (int pass = 0; pass < 2; pass++) {
    for (int i = 0; i < 2; i++) {
      fz_snprintf(file, sizeof file, "%s/%s-%s.%s", font_dir, name, pass ? "Regular" : style, extensions[i]);
      if (!fz_file_exists(ctx, file)) continue;
      fz_font *font = fz_new_font_from_file(ctx, NULL, file, 0, 0);
      fz_font_flags_t *flags = fz_font_flags(font);
      if (flags && pass) {
        flags->fake_bold = bold;
        flags->fake_italic = italic;
      }
      return font;
    }
  }
  if (strlen(name) < sizeof missing[0]) fz_strlcpy(missing[next++ % 4], name, sizeof missing[0]);
  return NULL;
}

static fz_context *new_context(rubrium_memory *memory) {
  fz_context *ctx = rubrium_new_context(memory, STORE_LIMIT);
  if (!ctx) return NULL;
  fz_try(ctx) {
    fz_register_document_handlers(ctx);
    fz_install_load_system_font_funcs(ctx, load_font, NULL, NULL);
  }
  fz_catch(ctx) {
    fz_drop_context(ctx);
    return NULL;
  }
  return ctx;
}

static int status_of(int code) {
  switch (code) {
    case FZ_ERROR_FORMAT:
    case FZ_ERROR_SYNTAX: return FE_ERR_CORRUPT;
    case FZ_ERROR_UNSUPPORTED: return FE_ERR_UNSUPPORTED;
    case FZ_ERROR_SYSTEM: return FE_ERR_IO;
    case FZ_ERROR_ABORT: return FE_ERR_CANCELLED;
    default: return FE_ERR_GENERIC;
  }
}

static int fail(fe_doc *d) {
  int code = fz_caught(d->ctx);
  fz_strlcpy(d->error, fz_convert_error(d->ctx, &code), sizeof d->error);
  // MuPDF reports a refused allocation as "malloc (n bytes) failed".
  if (code == FZ_ERROR_LIMIT || (code == FZ_ERROR_SYSTEM && strstr(d->error, "alloc"))) return FE_ERR_TOO_LARGE;
  return status_of(code);
}

static void drop_starts(fe_doc *d) {
  for (int i = 0; i < d->chapters; i++)
    if (d->starts && d->starts[i]) free(d->starts[i]);
  free(d->starts);
  free(d->starts_pages);
  d->starts = NULL;
  d->starts_pages = NULL;
  d->chapters = 0;
}

static int chapter_pages(fe_doc *d, int chapter) {
  int n = fz_count_chapter_pages(d->ctx, d->doc, chapter);
  if (n < 0 || n > MAX_PAGES) fz_throw(d->ctx, FZ_ERROR_LIMIT, "too many pages");
  return n;
}

fe_doc *fe_open(const char *path, const char *kind, int32_t *status, char *message, int32_t message_size) {
  fe_doc *d = calloc(1, sizeof *d);
  fz_stream *stream = NULL;
  *status = FE_ERR_GENERIC;
  if (message && message_size > 0) message[0] = 0;
  if (!d) return NULL;
  d->ctx = new_context(&d->memory);
  if (!d->ctx) {
    free(d);
    return NULL;
  }
  fz_var(stream);
  fz_try(d->ctx) {
    if (!strcmp(kind, "djvu") || !strcmp(kind, "djv")) {
      d->doc = rubrium_djvu_open(d->ctx, path);
      d->is_djvu = 1;
    } else {
      stream = fz_open_file(d->ctx, path);
      d->doc = fz_open_document_with_stream(d->ctx, kind, stream);
    }
    *status = fz_needs_password(d->ctx, d->doc) ? FE_ERR_PASSWORD : FE_OK;
  }
  fz_always(d->ctx) fz_drop_stream(d->ctx, stream);
  fz_catch(d->ctx) {
    *status = fail(d);
    if (message) fz_strlcpy(message, d->error, message_size);
    fe_close(d);
    return NULL;
  }
  return d;
}

void fe_close(fe_doc *d) {
  if (!d) return;
  drop_starts(d);
  fz_drop_document(d->ctx, d->doc);
  fz_drop_context(d->ctx);
  free(d);
}

const char *fe_last_error(fe_doc *d) { return d->error; }

int32_t fe_needs_password(fe_doc *d) {
  int needs = 0;
  fz_try(d->ctx) needs = fz_needs_password(d->ctx, d->doc);
  fz_catch(d->ctx) fail(d);
  return needs;
}

int32_t fe_authenticate(fe_doc *d, const char *password) {
  int ok = 0;
  fz_try(d->ctx) ok = fz_authenticate_password(d->ctx, d->doc, password);
  fz_catch(d->ctx) fail(d);
  return ok != 0;
}

int32_t fe_is_reflowable(fe_doc *d) {
  int result = 0;
  fz_try(d->ctx) result = fz_is_document_reflowable(d->ctx, d->doc);
  fz_catch(d->ctx) fail(d);
  return result;
}

int32_t fe_layout(fe_doc *d, float w, float h, float em, int32_t publisher_css, const char *user_css) {
  int status = FE_OK;
  drop_starts(d);
  fz_try(d->ctx) {
    fz_style_document(d->ctx, d->doc, publisher_css, user_css);
    fz_layout_document(d->ctx, d->doc, w, h, em);
  }
  fz_catch(d->ctx) status = fail(d);
  return status;
}

int32_t fe_chapter_count(fe_doc *d) {
  int n = -1;
  fz_try(d->ctx) n = fz_count_chapters(d->ctx, d->doc);
  fz_catch(d->ctx) fail(d);
  return n;
}

int32_t fe_page_count(fe_doc *d, int32_t chapter) {
  int n = -1;
  fz_try(d->ctx) n = chapter_pages(d, chapter);
  fz_catch(d->ctx) fail(d);
  return n;
}

int32_t fe_page_size(fe_doc *d, int32_t chapter, int32_t number, float *w, float *h) {
  int status = FE_OK;
  fz_page *page = NULL;
  fz_var(page);
  fz_try(d->ctx) {
    page = fz_load_chapter_page(d->ctx, d->doc, chapter, number);
    fz_rect r = fz_bound_page(d->ctx, page);
    *w = r.x1 - r.x0;
    *h = r.y1 - r.y0;
  }
  fz_always(d->ctx) fz_drop_page(d->ctx, page);
  fz_catch(d->ctx) status = fail(d);
  return status;
}

int32_t fe_render(fe_doc *d, int32_t chapter, int32_t number, float scale, int32_t x, int32_t y, int32_t w, int32_t h, uint32_t paper, uint32_t ink, int32_t tint, uint8_t *rgba) {
  fz_context *ctx = d->ctx;
  int status = FE_OK;
  fz_page *page = NULL;
  fz_pixmap *pix = NULL;
  fz_device *dev = NULL;
  fz_var(page);
  fz_var(pix);
  fz_var(dev);
  fz_try(ctx) {
    page = fz_load_chapter_page(ctx, d->doc, chapter, number);
    fz_rect r = fz_bound_page(ctx, page);
    // Alpha is kept so the buffer is directly RGBA; the background is opaque.
    pix = fz_new_pixmap_with_bbox_and_data(ctx, fz_device_rgb(ctx), fz_make_irect(x, y, x + w, y + h), NULL, 1, rgba);
    uint8_t pr = tint ? 255 : (paper >> 16) & 255, pg = tint ? 255 : (paper >> 8) & 255, pb = tint ? 255 : paper & 255;
    for (size_t i = 0, n = (size_t)w * h; i < n; i++) {
      rgba[i * 4] = pr;
      rgba[i * 4 + 1] = pg;
      rgba[i * 4 + 2] = pb;
      rgba[i * 4 + 3] = 255;
    }
    dev = fz_new_draw_device(ctx, fz_identity, pix);
    fz_run_page(ctx, page, dev, fz_concat(fz_translate(-r.x0, -r.y0), fz_scale(scale, scale)), NULL);
    fz_close_device(ctx, dev);
    if (tint) fz_tint_pixmap(ctx, pix, (int)(ink & 0xffffff), (int)(paper & 0xffffff));
  }
  fz_always(ctx) {
    fz_drop_device(ctx, dev);
    fz_drop_pixmap(ctx, pix);
    fz_drop_page(ctx, page);
  }
  fz_catch(ctx) status = fail(d);
  return status;
}

int32_t fe_is_significant(int32_t c) {
  if (c <= 32 || c == '-' || c == 0xA0 || c == 0xAD || c == 0xFEFF || c == 0xFFFD) return 0;
  if (c >= 0x2000 && c <= 0x2011) return 0;  // typographic spaces, zero-width marks, hyphens
  return !(c == 0x2028 || c == 0x2029 || c == 0x202F || c == 0x205F || c == 0x3000);
}

static int count_chars(fz_stext_page *text, int significant) {
  int n = 0;
  for (fz_stext_block *b = text->first_block; b; b = b->next) {
    if (b->type != FZ_STEXT_BLOCK_TEXT) continue;
    for (fz_stext_line *l = b->u.t.first_line; l; l = l->next)
      for (fz_stext_char *c = l->first_char; c; c = c->next)
        if (!significant || fe_is_significant(c->c)) n++;
  }
  return n;
}

static fz_stext_page *load_text(fe_doc *d, int chapter, int number) {
  fz_stext_options options = {0};
  return fz_new_stext_page_from_chapter_page_number(d->ctx, d->doc, chapter, number, &options);
}

int32_t fe_page_text(fe_doc *d, int32_t chapter, int32_t number, fe_char **out) {
  fz_context *ctx = d->ctx;
  fz_stext_page *text = NULL;
  int n = 0;
  *out = NULL;
  fz_var(text);
  fz_try(ctx) {
    text = load_text(d, chapter, number);
    n = count_chars(text, 0);
    fe_char *chars = malloc(sizeof(fe_char) * (n ? n : 1)), *p = chars;
    if (!chars) fz_throw(ctx, FZ_ERROR_SYSTEM, "out of memory");
    for (fz_stext_block *b = text->first_block; b; b = b->next) {
      if (b->type != FZ_STEXT_BLOCK_TEXT) continue;
      for (fz_stext_line *l = b->u.t.first_line; l; l = l->next) {
        for (fz_stext_char *c = l->first_char; c; c = c->next, p++) {
          fz_rect r = fz_rect_from_quad(c->quad);
          p->c = c->c;
          p->flags = (c->bidi & 1) ? FE_CHAR_RTL : 0;
          if (!c->next) p->flags |= FE_CHAR_LINE_END | (l->next ? 0 : FE_CHAR_BLOCK_END);
          p->x0 = r.x0;
          p->y0 = r.y0;
          p->x1 = r.x1;
          p->y1 = r.y1;
        }
      }
    }
    *out = chars;
  }
  fz_always(ctx) fz_drop_stext_page(ctx, text);
  fz_catch(ctx) {
    fail(d);
    return -1;
  }
  return n;
}

static int ensure_starts(fe_doc *d, int chapter) {
  fz_context *ctx = d->ctx;
  int ok = 1;
  int *table = NULL;
  fz_stext_page *text = NULL;
  fz_var(table);
  fz_var(text);
  fz_try(ctx) {
    if (!d->starts) {
      int n = fz_count_chapters(ctx, d->doc);
      if (n < 1) fz_throw(ctx, FZ_ERROR_FORMAT, "the document has no chapters");
      d->starts = calloc(n, sizeof(int *));
      d->starts_pages = calloc(n, sizeof(int));
      if (!d->starts || !d->starts_pages) {
        drop_starts(d);
        fz_throw(ctx, FZ_ERROR_SYSTEM, "out of memory");
      }
      d->chapters = n;
    }
    if (chapter < 0 || chapter >= d->chapters) fz_throw(ctx, FZ_ERROR_ARGUMENT, "chapter out of range");
    if (!d->starts[chapter]) {
      int pages = chapter_pages(d, chapter), total = 0;
      table = calloc((size_t)pages + 1, sizeof *table);
      if (!table) fz_throw(ctx, FZ_ERROR_SYSTEM, "out of memory");
      for (int i = 0; i < pages; i++) {
        table[i] = total;
        text = load_text(d, chapter, i);
        total += count_chars(text, 1);
        fz_drop_stext_page(ctx, text);
        text = NULL;
      }
      table[pages] = total;
      d->starts[chapter] = table;
      d->starts_pages[chapter] = pages;
      table = NULL;
    }
  }
  fz_always(ctx) {
    fz_drop_stext_page(ctx, text);
    free(table);
  }
  fz_catch(ctx) {
    fail(d);
    ok = 0;
  }
  return ok;
}

int32_t fe_page_start_offset(fe_doc *d, int32_t chapter, int32_t page) {
  if (!ensure_starts(d, chapter)) return -1;
  int pages = d->starts_pages[chapter];
  return d->starts[chapter][page < 0 ? 0 : page > pages ? pages : page];
}

int32_t fe_pictures_after(fe_doc *d, int32_t chapter, int32_t page) {
  if (!ensure_starts(d, chapter)) return -1;
  const int *starts = d->starts[chapter];
  int n = 0;
  while (page + n >= 0 && page + n < d->starts_pages[chapter] && starts[page + n] == starts[page + n + 1]) n++;
  return n;
}

int32_t fe_page_for_offset(fe_doc *d, int32_t chapter, int32_t offset, int32_t pictures) {
  if (!ensure_starts(d, chapter)) return -1;
  const int *starts = d->starts[chapter];
  int pages = d->starts_pages[chapter], page = 0;
  // The page holding the character at `offset`, or one past the last page.
  while (page < pages && starts[page + 1] <= offset) page++;
  // Then back over the pictures before it, but never over other text.
  while (pictures > 0 && page > 0 && starts[page - 1] == starts[page]) page--, pictures--;
  return page < pages ? page : pages > 0 ? pages - 1 : 0;
}

static int has_content_below(fe_doc *d, int chapter, int page, float y) {
  fz_context *ctx = d->ctx;
  fz_stext_options options = {FZ_STEXT_PRESERVE_IMAGES};
  fz_stext_page *text = fz_new_stext_page_from_chapter_page_number(ctx, d->doc, chapter, page, &options);
  int found = 0;
  for (fz_stext_block *b = text->first_block; b && !found; b = b->next) {
    if (b->type == FZ_STEXT_BLOCK_IMAGE) found = b->bbox.y1 > y + 1;
    if (b->type != FZ_STEXT_BLOCK_TEXT) continue;
    for (fz_stext_line *l = b->u.t.first_line; l && !found; l = l->next)
      // Judged by the middle: a line's box may reach past the next line's top.
      if ((l->bbox.y0 + l->bbox.y1) / 2 > y)
        for (fz_stext_char *c = l->first_char; c && !found; c = c->next) found = fe_is_significant(c->c);
  }
  fz_drop_stext_page(ctx, text);
  return found;
}

int32_t fe_page_with_content(fe_doc *d, int32_t chapter, int32_t page, float y) {
  fz_context *ctx = d->ctx;
  int i = page;
  fz_var(i);
  fz_try(ctx) {
    int pages = chapter_pages(d, chapter);
    for (; i < pages; i++, y = -1e6f)
      if (has_content_below(d, chapter, i, y)) break;
  }
  fz_catch(ctx) {
    fail(d);
    return page;
  }
  return i;
}

// --- JSON -------------------------------------------------------------------

static void json_string(fz_context *ctx, fz_buffer *b, const char *s) {
  int c;
  fz_append_byte(ctx, b, '"');
  while (s && *s) {
    s += fz_chartorune(&c, s);
    if (c == '"' || c == '\\') fz_append_printf(ctx, b, "\\%c", c);
    else if (c < 32) fz_append_printf(ctx, b, "\\u%04x", c);
    else fz_append_rune(ctx, b, c);
  }
  fz_append_byte(ctx, b, '"');
}

// JSON has no way to write an infinite number, and a damaged file may hold one.
// Printed with %f: MuPDF's %g writes .5, which is not JSON either.
static float sane(float v) { return v > -1e6f && v < 1e6f ? v : 0; }

static char *take_string(fz_context *ctx, fz_buffer *b) {
  size_t n = b->len;
  char *s = malloc(n + 1);
  if (!s) fz_throw(ctx, FZ_ERROR_SYSTEM, "out of memory");
  memcpy(s, b->data, n);
  s[n] = 0;
  return s;
}

// A link into the document that leads nowhere must not cost the others.
static fz_location resolve(fe_doc *d, const char *uri, float *x, float *y) {
  fz_context *ctx = d->ctx;
  fz_location loc = fz_make_location(-1, -1);
  fz_var(loc);
  fz_try(ctx) loc = fz_resolve_link(ctx, d->doc, uri, x, y);
  fz_catch(ctx) {
    fz_rethrow_if(ctx, FZ_ERROR_SYSTEM);
    fz_report_error(ctx);
  }
  return loc;
}

static void outline_items(fe_doc *d, fz_buffer *b, fz_outline *node, int level, int *first) {
  fz_context *ctx = d->ctx;
  for (; node; node = node->next) {
    fz_location loc = node->page;
    if (loc.page < 0 && node->uri && !fz_is_external_link(ctx, node->uri)) loc = resolve(d, node->uri, NULL, NULL);
    if (node->title) {
      fz_append_printf(ctx, b, "%s{\"level\":%d,\"chapter\":%d,\"page\":%d,\"title\":", *first ? "" : ",", level, loc.chapter, loc.page);
      json_string(ctx, b, node->title);
      fz_append_byte(ctx, b, '}');
      *first = 0;
    }
    if (level < 32) outline_items(d, b, node->down, level + 1, first);
  }
}

char *fe_outline_json(fe_doc *d) {
  fz_context *ctx = d->ctx;
  fz_outline *outline = NULL;
  fz_buffer *b = NULL;
  char *result = NULL;
  int first = 1;
  fz_var(outline);
  fz_var(b);
  fz_try(ctx) {
    outline = fz_load_outline(ctx, d->doc);
    b = fz_new_buffer(ctx, 1024);
    fz_append_byte(ctx, b, '[');
    outline_items(d, b, outline, 0, &first);
    fz_append_byte(ctx, b, ']');
    result = take_string(ctx, b);
  }
  fz_always(ctx) {
    fz_drop_outline(ctx, outline);
    fz_drop_buffer(ctx, b);
  }
  fz_catch(ctx) fail(d);
  return result;
}

char *fe_links_json(fe_doc *d, int32_t chapter, int32_t number) {
  fz_context *ctx = d->ctx;
  fz_page *page = NULL;
  fz_link *links = NULL;
  fz_buffer *b = NULL;
  char *result = NULL;
  fz_var(page);
  fz_var(links);
  fz_var(b);
  fz_try(ctx) {
    page = fz_load_chapter_page(ctx, d->doc, chapter, number);
    links = fz_load_links(ctx, page);
    b = fz_new_buffer(ctx, 256);
    fz_append_byte(ctx, b, '[');
    for (fz_link *l = links; l; l = l->next) {
      int external = fz_is_external_link(ctx, l->uri);
      float y = 0;
      fz_location loc = external ? fz_make_location(-1, -1) : resolve(d, l->uri, NULL, &y);
      if (!(y > 0)) y = 0;
      fz_append_printf(ctx, b, "%s{\"rect\":[%.3f,%.3f,%.3f,%.3f],\"chapter\":%d,\"page\":%d,\"y\":%.3f,\"uri\":", l == links ? "" : ",", sane(l->rect.x0), sane(l->rect.y0), sane(l->rect.x1), sane(l->rect.y1), loc.chapter, loc.page, sane(y));
      json_string(ctx, b, external ? l->uri : "");
      fz_append_byte(ctx, b, '}');
    }
    fz_append_byte(ctx, b, ']');
    result = take_string(ctx, b);
  }
  fz_always(ctx) {
    fz_drop_link(ctx, links);
    fz_drop_page(ctx, page);
    fz_drop_buffer(ctx, b);
  }
  fz_catch(ctx) fail(d);
  return result;
}

char *fe_metadata_json(fe_doc *d) {
  static const char *keys[][2] = {
      {"title", FZ_META_INFO_TITLE}, {"author", FZ_META_INFO_AUTHOR}, {"subject", FZ_META_INFO_SUBJECT},
      {"date", FZ_META_INFO_CREATIONDATE}, {"format", FZ_META_FORMAT}};
  fz_context *ctx = d->ctx;
  fz_buffer *b = NULL;
  char *result = NULL, value[1024];
  fz_var(b);
  fz_try(ctx) {
    b = fz_new_buffer(ctx, 256);
    fz_append_byte(ctx, b, '{');
    int first = 1;
    for (size_t i = 0; i < nelem(keys); i++) {
      if (fz_lookup_metadata(ctx, d->doc, keys[i][1], value, sizeof value) <= 1) continue;
      fz_append_printf(ctx, b, "%s\"%s\":", first ? "" : ",", keys[i][0]);
      json_string(ctx, b, value);
      first = 0;
    }
    fz_append_byte(ctx, b, '}');
    result = take_string(ctx, b);
  }
  fz_always(ctx) fz_drop_buffer(ctx, b);
  fz_catch(ctx) fail(d);
  return result;
}

void fe_free(void *ptr) { free(ptr); }

// --- PDF conversion -----------------------------------------------------------

// The page of the finished PDF, or -1 if the target does not exist.
static int flat_page(fe_doc *d, pdf_document *pdf, fz_location loc) {
  int page = loc.page < 0 ? -1 : fz_page_number_from_location(d->ctx, d->doc, loc);
  return page < pdf_count_pages(d->ctx, pdf) ? page : -1;
}

static void copy_outline(fe_doc *d, pdf_document *pdf, fz_outline_iterator *it, fz_outline *node, int depth) {
  fz_context *ctx = d->ctx;
  char *uri = NULL;
  fz_var(uri);
  for (; node; node = node->next) {
    fz_location loc = node->page;
    if (loc.page < 0 && node->uri && !fz_is_external_link(ctx, node->uri)) loc = resolve(d, node->uri, NULL, NULL);
    int page = flat_page(d, pdf, loc);
    fz_outline_item item = {0};
    item.title = node->title ? node->title : "";
    uri = page >= 0 ? fz_format_link_uri(ctx, &pdf->super, fz_make_link_dest_xyz(0, page, node->x, node->y, 0)) : NULL;
    item.uri = uri;
    fz_try(ctx) fz_outline_iterator_insert(ctx, it, &item);
    fz_always(ctx) fz_free(ctx, uri);
    fz_catch(ctx) fz_rethrow(ctx);
    if (node->down && depth < 32) {
      fz_outline_iterator_prev(ctx, it);
      fz_outline_iterator_down(ctx, it);
      copy_outline(d, pdf, it, node->down, depth + 1);
      fz_outline_iterator_up(ctx, it);
      fz_outline_iterator_next(ctx, it);
    }
  }
}

static void copy_page(fe_doc *d, pdf_document *pdf, int chapter, int number) {
  fz_context *ctx = d->ctx;
  fz_page *page = NULL;
  fz_device *dev = NULL;
  pdf_obj *resources = NULL, *object = NULL;
  fz_buffer *contents = NULL;
  fz_var(page);
  fz_var(dev);
  fz_var(resources);
  fz_var(object);
  fz_var(contents);
  fz_try(ctx) {
    page = fz_load_chapter_page(ctx, d->doc, chapter, number);
    fz_rect box = fz_bound_page(ctx, page);
    fz_matrix move = fz_translate(-box.x0, -box.y0);
    box = fz_transform_rect(box, move);
    dev = pdf_page_write(ctx, pdf, box, &resources, &contents);
    fz_run_page(ctx, page, dev, move, NULL);
    fz_close_device(ctx, dev);
    fz_drop_device(ctx, dev);
    dev = NULL;
    object = pdf_add_page(ctx, pdf, box, 0, resources, contents);
    pdf_insert_page(ctx, pdf, -1, object);
  }
  fz_always(ctx) {
    fz_drop_device(ctx, dev);
    fz_drop_page(ctx, page);
    fz_drop_buffer(ctx, contents);
    pdf_drop_obj(ctx, resources);
    pdf_drop_obj(ctx, object);
  }
  fz_catch(ctx) fz_rethrow(ctx);
}

static void copy_links(fe_doc *d, pdf_document *pdf, int chapter, int number, int target) {
  fz_context *ctx = d->ctx;
  fz_page *page = NULL;
  pdf_page *out = NULL;
  fz_link *links = NULL;
  char *uri = NULL;
  fz_var(page);
  fz_var(out);
  fz_var(links);
  fz_var(uri);
  fz_try(ctx) {
    page = fz_load_chapter_page(ctx, d->doc, chapter, number);
    links = fz_load_links(ctx, page);
    if (links) out = pdf_load_page(ctx, pdf, target);
    for (fz_link *l = links; l; l = l->next) {
      if (fz_is_external_link(ctx, l->uri)) {
        uri = fz_strdup(ctx, l->uri);
      } else {
        float x = 0, y = 0;
        int dest = flat_page(d, pdf, resolve(d, l->uri, &x, &y));
        if (dest < 0) continue;
        uri = fz_format_link_uri(ctx, &pdf->super, fz_make_link_dest_xyz(0, dest, x, y, 0));
      }
      fz_drop_link(ctx, pdf_create_link(ctx, out, l->rect, uri));
      fz_free(ctx, uri);
      uri = NULL;
    }
  }
  fz_always(ctx) {
    fz_free(ctx, uri);
    fz_drop_link(ctx, links);
    fz_drop_page(ctx, (fz_page *)out);
    fz_drop_page(ctx, page);
  }
  // A malformed link must not cost the reader the page it sits on.
  fz_catch(ctx) fz_report_error(ctx);
}

int32_t fe_convert_to_pdf(fe_doc *d, const char *out_path, const char *title, const char *author, fe_progress *progress) {
  fz_context *ctx = d->ctx;
  int status = FE_OK;
  pdf_document *pdf = NULL;
  fz_outline *outline = NULL;
  fz_outline_iterator *it = NULL;
  fz_var(pdf);
  fz_var(outline);
  fz_var(it);
  rubrium_djvu_set_full_resolution(d->doc, 1);
  fz_try(ctx) {
    int chapters = fz_count_chapters(ctx, d->doc), total = 0, done = 0;
    for (int c = 0; c < chapters; c++) {
      if (progress && progress->cancel) fz_throw(ctx, FZ_ERROR_ABORT, "cancelled");
      total += chapter_pages(d, c);
      if (total > MAX_PAGES) fz_throw(ctx, FZ_ERROR_LIMIT, "too many pages");
    }
    if (total == 0) fz_throw(ctx, FZ_ERROR_FORMAT, "the document has no pages");
    if (progress) progress->total = total;
    pdf = pdf_create_document(ctx);
    for (int c = 0; c < chapters; c++) {
      int pages = fz_count_chapter_pages(ctx, d->doc, c);
      for (int p = 0; p < pages; p++) {
        if (progress && progress->cancel) fz_throw(ctx, FZ_ERROR_ABORT, "cancelled");
        copy_page(d, pdf, c, p);
        done++;
        if (progress) progress->done = done;
      }
    }
    done = 0;
    for (int c = 0; c < chapters; c++) {
      int pages = fz_count_chapter_pages(ctx, d->doc, c);
      if (progress && progress->cancel) fz_throw(ctx, FZ_ERROR_ABORT, "cancelled");
      for (int p = 0; p < pages; p++) copy_links(d, pdf, c, p, done++);
    }
    outline = fz_load_outline(ctx, d->doc);
    if (outline) {
      it = pdf_new_outline_iterator(ctx, pdf);
      copy_outline(d, pdf, it, outline, 0);
    }
    if (title && *title) fz_set_metadata(ctx, &pdf->super, FZ_META_INFO_TITLE, title);
    if (author && *author) fz_set_metadata(ctx, &pdf->super, FZ_META_INFO_AUTHOR, author);
    fz_set_metadata(ctx, &pdf->super, FZ_META_INFO_PRODUCER, "Rubrium");
    pdf_subset_fonts(ctx, pdf, 0, NULL);
    pdf_write_options options = pdf_default_write_options;
    options.do_compress = 1;
    options.do_compress_images = 1;
    options.do_compress_fonts = 1;
    options.do_garbage = 2;
    pdf_save_document(ctx, pdf, out_path, &options);
  }
  fz_always(ctx) {
    fz_drop_outline_iterator(ctx, it);
    fz_drop_outline(ctx, outline);
    pdf_drop_document(ctx, pdf);
    rubrium_djvu_set_full_resolution(d->doc, 0);
  }
  fz_catch(ctx) {
    status = fail(d);
    remove(out_path);
  }
  return status;
}
