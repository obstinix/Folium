// PostScript to PDF, built as a library of its own because Ghostscript
// carries different copies of libraries that MuPDF also contains.
// SPDX-License-Identifier: AGPL-3.0-or-later
#ifndef RUBRIUM_PS_H
#define RUBRIUM_PS_H
#include <stdint.h>

#if defined(_WIN32)
#define FP_API __declspec(dllexport)
#else
#define FP_API __attribute__((visibility("default")))
#endif

enum { FP_OK = 0, FP_FAILED = 1, FP_TIMEOUT = 2, FP_BUSY = 3, FP_TOO_LARGE = 4 };

// Interprets the PostScript file at [in_path] without access to any other file
// and writes a PDF. [temp_dir] must be writable. Gives up after [max_seconds],
// because a PostScript program may run for ever, or when it writes too much.
// Not reentrant.
FP_API int32_t fp_postscript_to_pdf(const char *in_path, const char *out_path, const char *temp_dir, int32_t max_seconds, char *message, int32_t message_size);
#endif
