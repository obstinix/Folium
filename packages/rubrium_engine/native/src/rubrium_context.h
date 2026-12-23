// SPDX-License-Identifier: AGPL-3.0-or-later
#ifndef RUBRIUM_CONTEXT_H
#define RUBRIUM_CONTEXT_H

#include "mupdf/fitz.h"

typedef struct {
  size_t used;
} rubrium_memory;

// A MuPDF context for one thread. It takes a limited amount of memory, because
// a small file can ask for any amount; what goes beyond fails like a full
// device does. `memory` must outlive the context.
fz_context *rubrium_new_context(rubrium_memory *memory, size_t store);

#endif
