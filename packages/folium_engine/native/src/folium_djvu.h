// SPDX-License-Identifier: AGPL-3.0-or-later
#ifndef FOLIUM_DJVU_H
#define FOLIUM_DJVU_H
#include "mupdf/fitz.h"
fz_document *folium_djvu_open(fz_context *ctx, const char *path);
// Conversion needs the scan's native resolution rather than screen resolution.
void folium_djvu_set_full_resolution(fz_document *doc, int enabled);
#endif
