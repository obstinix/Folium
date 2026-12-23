// SPDX-License-Identifier: AGPL-3.0-or-later
#include "rubrium_ps.h"

#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#if defined(_WIN32)
#include <windows.h>
#else
#include <sys/statvfs.h>
#endif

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

// A program can write without end, most of it to temporary files that no longer
// have a name. So the free space tells: it may shrink by this much, and this much
// has to be left.
#define MAX_WRITTEN ((int64_t)1 << 30)
#define MIN_ROOM ((int64_t)50 << 20)
#define CLOSING 10

typedef struct {
  int64_t checked;       // the second of the last check
  int64_t used, limit;   // seconds
  int stopped;  // FP_TIMEOUT or FP_TOO_LARGE
  const char *temp_dir;
  int64_t room;  // free space at the start, or -1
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

// Not the time of day, which may be corrected meanwhile.
static int64_t seconds(void) {
#if defined(_WIN32)
  return (int64_t)(GetTickCount64() / 1000);
#else
  struct timespec t;
  clock_gettime(CLOCK_MONOTONIC, &t);
  return t.tv_sec;
#endif
}

static int64_t free_space(const char *dir) {
#if defined(_WIN32)
  ULARGE_INTEGER bytes;
  return GetDiskFreeSpaceExA(dir, &bytes, NULL, NULL) ? (int64_t)bytes.QuadPart : -1;
#else
  struct statvfs disk;
  return statvfs(dir, &disk) ? -1 : (int64_t)disk.f_bavail * (int64_t)disk.f_frsize;
#endif
}

static int writes_too_much(const job *j) {
  int64_t room = free_space(j->temp_dir);
  return j->room >= 0 && room >= 0 && (room < MIN_ROOM || j->room - room > MAX_WRITTEN);
}

int gp_check_interrupts(const void *memory) {
  job *j = current;
  if (!j) return 0;
  int64_t now = seconds();
  if (now != j->checked) {
    // A long gap means that the system had frozen the app.
    j->used += now - j->checked > 5 ? 1 : now - j->checked;
    j->checked = now;
    if (j->used > j->limit) j->stopped = FP_TIMEOUT;
    else if (writes_too_much(j)) j->stopped = FP_TOO_LARGE;
  }
  return j->stopped ? gs_error_Fatal : 0;
}

int32_t fp_postscript_to_pdf(const char *in_path, const char *out_path, const char *temp_dir, int32_t max_seconds, char *message, int32_t size) {
  static atomic_flag busy = ATOMIC_FLAG_INIT;
  if (atomic_flag_test_and_set(&busy)) return FP_BUSY;
  index_resources();
#if defined(_WIN32)
  _putenv_s("TEMP", temp_dir);
#else
  // Changing the environment is unsafe while other threads read it, so only once.
  const char *set = getenv("TMPDIR");
  if (!set || strcmp(set, temp_dir)) setenv("TMPDIR", temp_dir, 1);
#endif

  // A percent sign in the output name would be taken for a page number.
  static const char option[] = "-sOutputFile=";
  char *output = malloc(strlen(out_path) * 2 + sizeof option);
  void *gs = NULL;
  int32_t status = FP_FAILED;
  if (size > 0) message[0] = 0;
  if (!output) goto done;
  memcpy(output, option, sizeof option);
  char *to = output + sizeof option - 1;
  for (const char *from = out_path; *from; from++) {
    if (*from == '%') *to++ = '%';
    *to++ = *from;
  }
  *to = 0;

  job j = {seconds(), 0, max_seconds, 0, temp_dir, free_space(temp_dir), message, size, 0};
  if (gsapi_new_instance(&gs, &j) < 0) goto done;
  current = &j;
  gsapi_set_stdio(gs, no_input, hear, hear);
  gsapi_set_arg_encoding(gs, GS_ARG_ENCODING_UTF8);
  // -K: at most this many kilobytes of memory.
  char *args[] = {"gs", "-q", "-K524288", "-dSAFER", "-dBATCH", "-dNOPAUSE", "-dEPSCrop", "-dPDFSTOPONERROR",
                  "-sDEVICE=pdfwrite", "-dCompatibilityLevel=1.7", "-dAutoRotatePages=/None", "-dSubsetFonts=true", output, "-f", (char *)in_path};
  int code = gsapi_init_with_args(gs, sizeof args / sizeof *args, args);
  // Closing runs parts of the program once more, so the watch goes on. There is
  // some time to finish the file, or to clean up after a stop.
  int stopped = j.stopped;
  j.stopped = 0;
  if (stopped || j.limit - j.used < CLOSING) j.limit = j.used + CLOSING;
  int closed = gsapi_exit(gs);
  if (!stopped) stopped = j.stopped;
  if (stopped) status = stopped;
  else if ((code == 0 || code == gs_error_Quit) && closed >= 0) status = FP_OK;
  gsapi_delete_instance(gs);
  current = NULL;

done:
  free(output);
  atomic_flag_clear(&busy);
  return status;
}
