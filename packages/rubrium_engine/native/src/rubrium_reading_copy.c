// Builds reading copies for containers MuPDF does not open directly.
// SPDX-License-Identifier: AGPL-3.0-or-later
#include <locale.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "archive.h"
#include "archive_entry.h"
#include "mobi.h"
#include "rubrium_context.h"
#include "rubrium_engine.h"

// A comic may unpack to this much at most. A picture hardly shrinks when it is
// packed, so an archive that grows a hundredfold is not a comic.
#define MAX_ENTRY (256u << 20)
#define MAX_TOTAL ((int64_t)2 << 30)
#define MAX_PAGES 20000
#define MAX_GROWTH 100
#define ALWAYS_ALLOWED ((int64_t)64 << 20)

static const char container_xml[] =
    "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
    "<container version=\"1.0\" xmlns=\"urn:oasis:names:tc:opendocument:xmlns:container\"><rootfiles>"
    "<rootfile full-path=\"OEBPS/content.opf\" media-type=\"application/oebps-package+xml\"/>"
    "</rootfiles></container>";

static void explain(char *message, int32_t size, const char *text) {
  if (message && size > 0) fz_strlcpy(message, text ? text : "", size);
}

static void add_entry(fz_context *ctx, fz_zip_writer *zip, const char *name, const void *data, size_t size, int compress) {
  fz_buffer *b = fz_new_buffer_from_shared_data(ctx, data, size);
  fz_try(ctx) fz_write_zip_entry(ctx, zip, name, b, compress);
  fz_always(ctx) fz_drop_buffer(ctx, b);
  fz_catch(ctx) fz_rethrow(ctx);
}

static void add_parts(fz_context *ctx, fz_zip_writer *zip, const MOBIPart *part, const char *prefix) {
  char name[128];
  for (; part; part = part->next) {
    MOBIFileMeta meta = mobi_get_filemeta_by_type(part->type);
    if (part->size == 0) continue;
    if (meta.type == T_OPF) fz_strlcpy(name, "OEBPS/content.opf", sizeof name);
    else fz_snprintf(name, sizeof name, "OEBPS/%s%05d.%s", prefix, (int)part->uid, meta.extension);
    int compressed = meta.type == T_JPG || meta.type == T_PNG || meta.type == T_GIF;
    add_entry(ctx, zip, name, part->data, part->size, !compressed);
  }
}

int32_t fe_kindle_to_epub(const char *in_path, const char *out_path, char *message, int32_t size) {
  int status = FE_OK;
  MOBIRawml *raw = NULL;
  MOBIData *m = mobi_init();
  if (!m) return FE_ERR_GENERIC;
  MOBI_RET ret = mobi_load_filename(m, in_path);
  if (ret != MOBI_SUCCESS) {
    explain(message, size, "not a readable Kindle file");
    status = ret == MOBI_FILE_UNSUPPORTED ? FE_ERR_UNSUPPORTED : ret == MOBI_FILE_NOT_FOUND ? FE_ERR_IO : FE_ERR_CORRUPT;
  } else if (mobi_is_encrypted(m)) {
    explain(message, size, "protected by DRM");
    status = FE_ERR_DRM;
  } else if (mobi_is_replica(m)) {
    explain(message, size, "Print Replica books are not supported");
    status = FE_ERR_UNSUPPORTED;
  } else if (!(raw = mobi_init_rawml(m)) || (ret = mobi_parse_rawml(raw, m)) != MOBI_SUCCESS) {
    explain(message, size, "the book content is damaged");
    status = ret == MOBI_FILE_ENCRYPTED || ret == MOBI_DRM_UNSUPPORTED ? FE_ERR_DRM : FE_ERR_CORRUPT;
  }
  if (status == FE_OK) {
    rubrium_memory memory;
    fz_context *ctx = rubrium_new_context(&memory, FZ_STORE_DEFAULT);
    fz_zip_writer *zip = NULL;
    if (!ctx) status = FE_ERR_GENERIC;
    else {
      fz_var(zip);
      fz_try(ctx) {
        zip = fz_new_zip_writer(ctx, out_path);
        add_entry(ctx, zip, "mimetype", "application/epub+zip", 20, 0);
        add_entry(ctx, zip, "META-INF/container.xml", container_xml, sizeof container_xml - 1, 1);
        add_parts(ctx, zip, raw->markup, "part");
        // The first flow is the raw text the parts were rebuilt from.
        if (raw->flow) add_parts(ctx, zip, raw->flow->next, "flow");
        add_parts(ctx, zip, raw->resources, "resource");
        fz_close_zip_writer(ctx, zip);
      }
      fz_always(ctx) fz_drop_zip_writer(ctx, zip);
      fz_catch(ctx) {
        explain(message, size, fz_caught_message(ctx));
        fz_report_error(ctx);
        remove(out_path);
        status = FE_ERR_IO;
      }
      fz_drop_context(ctx);
    }
  }
  mobi_free_rawml(raw);
  mobi_free(m);
  return status;
}

static int is_page(const char *name) {
  static const char *extensions[] = {".jpg", ".jpeg", ".png", ".gif", ".bmp", ".webp", ".tif", ".tiff", ".jp2", ".jxl"};
  const char *base = strrchr(name, '/');
  const char *dot = strrchr(name, '.');
  base = base ? base + 1 : name;
  if (!dot || base[0] == '.' || strstr(name, "__MACOSX")) return 0;
  // Nothing unpacks the copy, but no honest comic has such names either.
  if (strlen(name) > 1000 || strstr(name, "../") || strstr(name, "..\\")) return 0;
  for (size_t i = 0; i < sizeof extensions / sizeof *extensions; i++)
    if (!fz_strcasecmp(dot, extensions[i])) return 1;
  return 0;
}

static int64_t file_size(fz_context *ctx, const char *path) {
  fz_stream *file = fz_open_file(ctx, path);
  int64_t size = 0;
  fz_var(size);
  fz_try(ctx) {
    fz_seek(ctx, file, 0, SEEK_END);
    size = fz_tell(ctx, file);
  }
  fz_always(ctx) fz_drop_stream(ctx, file);
  fz_catch(ctx) fz_rethrow(ctx);
  return size;
}

static int too_much(int64_t total, int64_t packed) {
  return total > MAX_TOTAL || (total > ALWAYS_ALLOWED && total / MAX_GROWTH > packed);
}

int32_t fe_rar_to_cbz(const char *in_path, const char *out_path, fe_progress *progress, char *message, int32_t size) {
  rubrium_memory memory;
  fz_context *ctx = rubrium_new_context(&memory, FZ_STORE_DEFAULT);
  struct archive *a = archive_read_new();
  struct archive_entry *entry;
  fz_zip_writer *zip = NULL;
  fz_buffer *buffer = NULL;
  int status = FE_OK, pages = 0, entries = 0, r;
  int64_t total = 0, packed = 0;
  if (!ctx || !a) {
    if (a) archive_read_free(a);
    fz_drop_context(ctx);
    return FE_ERR_GENERIC;
  }
  archive_read_support_format_rar(a);
  archive_read_support_format_rar5(a);
  // Comics are often renamed archives; accept the common ones too.
  archive_read_support_format_zip(a);
  archive_read_support_format_7zip(a);
  archive_read_support_format_tar(a);
  fz_var(zip);
  fz_var(buffer);
  fz_var(pages);
  fz_var(entries);
  fz_var(status);
  fz_var(total);
  fz_var(packed);
  fz_try(ctx) {
    if (archive_read_open_filename(a, in_path, 65536) != ARCHIVE_OK) {
      status = FE_ERR_CORRUPT;
      fz_throw(ctx, FZ_ERROR_FORMAT, "not a readable comic archive");
    }
    packed = file_size(ctx, in_path);
    zip = fz_new_zip_writer(ctx, out_path);
    while ((r = archive_read_next_header(a, &entry)) == ARCHIVE_OK || r == ARCHIVE_WARN) {
      if (progress && progress->cancel) {
        status = FE_ERR_CANCELLED;
        fz_throw(ctx, FZ_ERROR_ABORT, "cancelled");
      }
      const char *name = archive_entry_pathname_utf8(entry);
      if (!name) name = archive_entry_pathname(entry);
      if (archive_entry_is_encrypted(entry)) {
        status = FE_ERR_PASSWORD;
        fz_throw(ctx, FZ_ERROR_FORMAT, "the archive is password protected");
      }
      if (!name || archive_entry_filetype(entry) == AE_IFDIR) continue;
      const char *slash = strrchr(name, '/');
      int info = !strcmp(slash ? slash + 1 : name, "ComicInfo.xml");
      if (!is_page(name) && !info) {
        // It may still have to be unpacked to reach what comes after it.
        if (archive_entry_size_is_set(entry) && archive_entry_size(entry) > 0) total += archive_entry_size(entry) < MAX_TOTAL ? archive_entry_size(entry) : MAX_TOTAL;
        if (too_much(total, packed)) {
          status = FE_ERR_TOO_LARGE;
          fz_throw(ctx, FZ_ERROR_LIMIT, "this archive unpacks to too much");
        }
        continue;
      }
      if (++entries > MAX_PAGES) {
        status = FE_ERR_TOO_LARGE;
        fz_throw(ctx, FZ_ERROR_LIMIT, "this archive has too many pages");
      }
      buffer = fz_new_buffer(ctx, 1 << 16);
      unsigned char chunk[32768];
      la_ssize_t got;
      while ((got = archive_read_data(a, chunk, sizeof chunk)) > 0) {
        fz_append_data(ctx, buffer, chunk, (size_t)got);
        total += got;
        if (buffer->len > MAX_ENTRY || too_much(total, packed)) {
          status = FE_ERR_TOO_LARGE;
          fz_throw(ctx, FZ_ERROR_LIMIT, "this archive unpacks to too much");
        }
      }
      if (got < 0) {
        status = FE_ERR_CORRUPT;
        fz_throw(ctx, FZ_ERROR_FORMAT, "a page in this archive is damaged");
      }
      if (buffer->len > 0) fz_write_zip_entry(ctx, zip, name, buffer, 0);
      if (is_page(name) && buffer->len > 0) pages++;
      fz_drop_buffer(ctx, buffer);
      buffer = NULL;
      if (progress) progress->done = pages;
    }
    if (r != ARCHIVE_EOF) {
      status = archive_read_has_encrypted_entries(a) == 1 ? FE_ERR_PASSWORD : FE_ERR_CORRUPT;
      fz_throw(ctx, FZ_ERROR_FORMAT, "the archive is damaged or protected");
    }
    if (pages == 0) {
      status = FE_ERR_EMPTY;
      fz_throw(ctx, FZ_ERROR_FORMAT, "the archive has no pages");
    }
    fz_close_zip_writer(ctx, zip);
  }
  fz_always(ctx) {
    fz_drop_buffer(ctx, buffer);
    fz_drop_zip_writer(ctx, zip);
    archive_read_free(a);
  }
  fz_catch(ctx) {
    explain(message, size, fz_caught_message(ctx));
    fz_report_error(ctx);
    remove(out_path);
    if (status == FE_OK) status = FE_ERR_IO;
  }
  fz_drop_context(ctx);
  return status;
}
