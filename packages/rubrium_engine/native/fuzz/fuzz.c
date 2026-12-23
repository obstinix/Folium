// Feeds damaged documents to the engine's C interface, the way the app uses it.
// See README.md in this folder. The first byte of an input picks the format.
// SPDX-License-Identifier: AGPL-3.0-or-later
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

#include "rubrium_engine.h"

static const char *const kinds[] = {"pdf", "epub", "fb2", "cbz", "xps", "djvu", "xhtml", "kindle", "rar"};
enum { KINDS = sizeof kinds / sizeof *kinds, KINDLE = 7, RAR = 8 };

static const char *folder(void) {
  const char *dir = getenv("FUZZ_DIR");
  return dir ? dir : ".";
}

static void read_document(const char *path, const char *kind, const char *pdf) {
  int32_t status;
  char message[256];
  fe_doc *doc = fe_open(path, kind, &status, message, sizeof message);
  if (!doc) return;
  if (status != FE_OK) fe_authenticate(doc, "password");
  if (fe_is_reflowable(doc)) fe_layout(doc, 360, 640, 16, 1, "@page{margin:20px}");
  fe_free(fe_metadata_json(doc));
  fe_free(fe_outline_json(doc));
  int32_t chapters = fe_chapter_count(doc);
  for (int32_t c = 0; c < chapters && c < 2; c++) {
    int32_t pages = fe_page_count(doc, c);
    for (int32_t p = 0; p < pages && p < 2; p++) {
      float w = 0, h = 0;
      fe_page_size(doc, c, p, &w, &h);
      fe_char *text = NULL;
      fe_page_text(doc, c, p, &text);
      fe_free(text);
      fe_free(fe_links_json(doc, c, p));
      fe_page_with_content(doc, c, p, 10);
      uint8_t *pixels = malloc(120 * 160 * 4);
      if (pixels) fe_render(doc, c, p, w > 1 ? 120 / w : 1, 0, 0, 120, 160, 0xffffff, 0, p & 1, pixels);
      free(pixels);
    }
    if (pages > 0 && pages < 20) {
      fe_page_for_offset(doc, c, fe_page_start_offset(doc, c, pages - 1), 1);
      fe_pictures_after(doc, c, 0);
    }
  }
  if (pdf && chapters == 1 && fe_page_count(doc, 0) < 4) fe_convert_to_pdf(doc, pdf, "Title", "Author", NULL);
  fe_close(doc);
}

int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
  char in[512], out[512], message[256];
  if (size < 2) return 0;
  int kind = data[0] % KINDS;
  snprintf(in, sizeof in, "%s/in-%d", folder(), (int)getpid());
  snprintf(out, sizeof out, "%s/out-%d", folder(), (int)getpid());
  FILE *file = fopen(in, "wb");
  if (!file) abort();
  fwrite(data + 1, 1, size - 1, file);
  fclose(file);
  if (kind == KINDLE) {
    if (fe_kindle_to_epub(in, out, message, sizeof message) == FE_OK) read_document(out, "epub", NULL);
  } else if (kind == RAR) {
    if (fe_rar_to_cbz(in, out, NULL, message, sizeof message) == FE_OK) read_document(out, "cbz", NULL);
  } else {
    read_document(in, kinds[kind], out);
  }
  remove(in);
  remove(out);
  return 0;
}
