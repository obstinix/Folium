// SPDX-License-Identifier: AGPL-3.0-or-later
#include "rubrium_context.h"

#include <stdlib.h>
#include <string.h>

#if defined(_WIN32)
#include <windows.h>
static SRWLOCK shared = SRWLOCK_INIT;
#define LOCK() AcquireSRWLockExclusive(&shared)
#define UNLOCK() ReleaseSRWLockExclusive(&shared)
#else
#include <pthread.h>
static pthread_mutex_t shared = PTHREAD_MUTEX_INITIALIZER;
#define LOCK() pthread_mutex_lock(&shared)
#define UNLOCK() pthread_mutex_unlock(&shared)
#endif

#define MEMORY_LIMIT ((size_t)(sizeof(void *) > 4 ? 768 : 384) << 20)
#define HEADER 16

// Each block remembers its size in front.
static size_t size_of(void *block) { return *(size_t *)((char *)block - HEADER); }

// HarfBuzz keeps a few blocks for good, so one context may release what another took.
static void give_back(rubrium_memory *memory, size_t size) { memory->used = memory->used > size ? memory->used - size : 0; }

static void *resize(void *state, void *old, size_t size) {
  rubrium_memory *memory = state;
  size_t before = old ? size_of(old) : 0;
  size_t others = memory->used > before ? memory->used - before : 0;
  if (size > MEMORY_LIMIT || others > MEMORY_LIMIT - size) return NULL;
  char *block = realloc(old ? (char *)old - HEADER : NULL, size + HEADER);
  if (!block) return NULL;
  *(size_t *)block = size;
  memory->used = others + size;
  return block + HEADER;
}

static void *take(void *state, size_t size) { return resize(state, NULL, size); }

static void release(void *state, void *block) {
  if (!block) return;
  give_back(state, size_of(block));
  free((char *)block - HEADER);
}

// MuPDF's text shaper and its JPEG 2000 decoder hold the current context in a
// global variable, guarded by this one lock. It must be the same for every
// context. The other locks guard data that contexts here never share.
static void lock(void *user, int which) {
  if (which == FZ_LOCK_FREETYPE) LOCK();
}

static void unlock(void *user, int which) {
  if (which == FZ_LOCK_FREETYPE) UNLOCK();
}

static void quiet(void *user, const char *message) {}

fz_context *rubrium_new_context(rubrium_memory *memory, size_t store) {
  static const fz_locks_context locks = {NULL, lock, unlock};
  memory->used = 0;
  fz_alloc_context alloc = {memory, take, resize, release};
  fz_context *ctx = fz_new_context(&alloc, &locks, store);
  if (!ctx) return NULL;
  fz_set_warning_callback(ctx, quiet, NULL);
  fz_set_error_callback(ctx, quiet, NULL);
  return ctx;
}
