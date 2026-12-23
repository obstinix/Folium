// Rubrium document engine: C API consumed through dart:ffi.
// SPDX-License-Identifier: AGPL-3.0-or-later
//
// Threading: a fe_doc may be used by one thread at a time. Different documents
// are fully independent, because each one owns its own MuPDF context.
#ifndef RUBRIUM_ENGINE_H
#define RUBRIUM_ENGINE_H

#include <stdint.h>

#if defined(_WIN32)
#define FE_API __declspec(dllexport)
#else
#define FE_API __attribute__((visibility("default")))
#endif

#ifdef __cplusplus
extern "C" {
#endif

enum {
  FE_OK = 0,
  FE_ERR_GENERIC = 1,
  FE_ERR_CORRUPT = 2,
  FE_ERR_UNSUPPORTED = 3,
  FE_ERR_DRM = 4,
  FE_ERR_PASSWORD = 5,
  FE_ERR_CANCELLED = 6,
  FE_ERR_IO = 7,
  FE_ERR_EMPTY = 8,
  FE_ERR_TOO_LARGE = 9,
};

enum { FE_CHAR_LINE_END = 1, FE_CHAR_BLOCK_END = 2, FE_CHAR_RTL = 4 };

typedef struct fe_doc fe_doc;

// One character of extracted text, in page points.
typedef struct {
  int32_t c;
  int32_t flags;
  float x0, y0, x1, y1;
} fe_char;

// Shared between the converting isolate (writes done/total) and the UI
// isolate (writes cancel).
typedef struct {
  volatile int32_t done;
  volatile int32_t total;
  volatile int32_t cancel;
} fe_progress;

FE_API const char *fe_version(void);
// Directory holding "<Family>-Regular.ttf", "-Bold", "-Italic", "-BoldItalic".
FE_API void fe_set_font_dir(const char *utf8_dir);

// kind is a lower-case extension such as "pdf", "epub" or "djvu".
FE_API fe_doc *fe_open(const char *path, const char *kind, int32_t *status, char *message, int32_t message_size);
FE_API void fe_close(fe_doc *doc);
FE_API const char *fe_last_error(fe_doc *doc);
FE_API int32_t fe_needs_password(fe_doc *doc);
FE_API int32_t fe_authenticate(fe_doc *doc, const char *password);
FE_API int32_t fe_is_reflowable(fe_doc *doc);

FE_API int32_t fe_layout(fe_doc *doc, float w, float h, float em, int32_t publisher_css, const char *user_css);
FE_API int32_t fe_chapter_count(fe_doc *doc);
FE_API int32_t fe_page_count(fe_doc *doc, int32_t chapter);
FE_API int32_t fe_page_size(fe_doc *doc, int32_t chapter, int32_t page, float *w, float *h);

// Renders the pixel rectangle (x, y, w, h) of the page at `scale` into RGBA.
// When tint is non-zero, black maps to `ink` and white to `paper` (0xRRGGBB).
FE_API int32_t fe_render(fe_doc *doc, int32_t chapter, int32_t page, float scale, int32_t x, int32_t y, int32_t w, int32_t h, uint32_t paper, uint32_t ink, int32_t tint, uint8_t *rgba);

// Returns the number of characters, or -1. *out is released with fe_free.
FE_API int32_t fe_page_text(fe_doc *doc, int32_t chapter, int32_t page, fe_char **out);

// Layout-independent positions: the count of significant characters (not
// spaces or hyphens) from the start of the chapter.
FE_API int32_t fe_page_start_offset(fe_doc *doc, int32_t chapter, int32_t page);
// Pages without text share the offset of the text after them. They are told
// apart by the number of such pages from the place up to that text.
FE_API int32_t fe_pictures_after(fe_doc *doc, int32_t chapter, int32_t page);
FE_API int32_t fe_page_for_offset(fe_doc *doc, int32_t chapter, int32_t offset, int32_t pictures);
FE_API int32_t fe_is_significant(int32_t codepoint);

// Link targets often stand in blank space above the heading they mean. Returns
// the page where the text or picture after height `y` of this one appears, or one
// past the last page when the chapter ends first.
FE_API int32_t fe_page_with_content(fe_doc *doc, int32_t chapter, int32_t page, float y);

// JSON strings, released with fe_free. NULL on failure.
FE_API char *fe_outline_json(fe_doc *doc);
FE_API char *fe_links_json(fe_doc *doc, int32_t chapter, int32_t page);
FE_API char *fe_metadata_json(fe_doc *doc);
FE_API void fe_free(void *ptr);

// Writes the document, as currently laid out, to a new PDF including its
// outline and links.
FE_API int32_t fe_convert_to_pdf(fe_doc *doc, const char *out_path, const char *title, const char *author, fe_progress *progress);

// Reading-copy builders. The input file is never modified.
FE_API int32_t fe_kindle_to_epub(const char *in_path, const char *out_path, char *message, int32_t message_size);
FE_API int32_t fe_rar_to_cbz(const char *in_path, const char *out_path, fe_progress *progress, char *message, int32_t message_size);

#ifdef __cplusplus
}
#endif
#endif
