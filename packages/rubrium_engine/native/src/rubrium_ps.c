// SPDX-License-Identifier: AGPL-3.0-or-later
#include "rubrium_ps.h"

#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#include "iapi.h"
#include "ierrors.h"

// Fonts and start-up files, packed by hook/ghostscript_resources.dart: a count,
// that many offsets, then nodes in the layout described in gsiorom.h.
extern const uint32_t rubrium_gs_resources[];
const uint32_t *gs_romfs[1024];
time_t gs_romfs_buildtime = 1;

static void index_resources(void) {
  if (gs_romfs[0]) return;
  uint32_t count = rubrium_gs_resources[0];
  if (count > 1023) count = 1023;
  for (uint32_t i = 0; i < count; i++) gs_romfs[i] = rubrium_gs_resources + rubrium_gs_resources[i + 1] / 4;
}

typedef struct {
  time_t deadline;
  int timed_out;
  char *message;
  int32_t size, length;
} job;

static int no_input(void *handle, char *buffer, int size) { return 0; }

// Keeps what the interpreter says so that a failure can be explained.
static int hear(void *handle, const char *text, int length) {
  job *j = handle;
  int room = j->size - 1 - j->length;
  int n = length < room ? length : room;
  if (n > 0) {
    memcpy(j->message + j->length, text, n);
    j->length += n;
    j->message[j->length] = 0;
  }
  return length;
}

// Ghostscript asks this regularly when built with CHECK_INTERRUPTS. The answer
// is a fatal error, which a PostScript program cannot catch and ignore.
static job *current;
int gp_check_interrupts(const void *memory) {
  if (!current || time(NULL) <= current->deadline) return 0;
  current->timed_out = 1;
  return gs_error_Fatal;
}

int32_t fp_postscript_to_pdf(const char *in_path, const char *out_path, const char *temp_dir, int32_t max_seconds, char *message, int32_t size) {
  static atomic_flag busy = ATOMIC_FLAG_INIT;
  if (atomic_flag_test_and_set(&busy)) return FP_BUSY;
  index_resources();
#if defined(_WIN32)
  _putenv_s("TEMP", temp_dir);
#else
  setenv("TMPDIR", temp_dir, 1);
#endif

  // A percent sign in the output name would be taken for a page number.
  char *output = malloc(strlen(out_path) * 2 + 16);
  void *gs = NULL;
  int32_t status = FP_FAILED;
  if (size > 0) message[0] = 0;
  if (!output) goto done;
  char *to = output + sprintf(output, "-sOutputFile=");
  for (const char *from = out_path; *from; from++) {
    if (*from == '%') *to++ = '%';
    *to++ = *from;
  }
  *to = 0;

  job j = {time(NULL) + max_seconds, 0, message, size, 0};
  if (gsapi_new_instance(&gs, &j) < 0) goto done;
  current = &j;
  gsapi_set_stdio(gs, no_input, hear, hear);
  gsapi_set_arg_encoding(gs, GS_ARG_ENCODING_UTF8);
  // -K: at most this many kilobytes of memory.
  char *args[] = {"gs", "-q", "-K524288", "-dSAFER", "-dBATCH", "-dNOPAUSE", "-dEPSCrop", "-dPDFSTOPONERROR",
                  "-sDEVICE=pdfwrite", "-dCompatibilityLevel=1.7", "-dAutoRotatePages=/None", "-dSubsetFonts=true", output, "-f", (char *)in_path};
  int code = gsapi_init_with_args(gs, sizeof args / sizeof *args, args);
  current = NULL;
  int closed = gsapi_exit(gs);
  if (j.timed_out) status = FP_TIMEOUT;
  else if ((code == 0 || code == gs_error_Quit) && closed >= 0) status = FP_OK;
  gsapi_delete_instance(gs);

done:
  free(output);
  atomic_flag_clear(&busy);
  return status;
}
