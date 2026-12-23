# Architecture

```
lib/                       the app (Flutter)
  library/ reader/ convert/ journal/ settings/    screens and their logic
  files/                   recognising, importing and handing over files
  metadata/                reading titles, authors and covers
  storage/                 database and folders
  core/ ui/                theme, shared state, icons and small widgets
packages/rubrium_engine/    the document engine
  native/src/              Rubrium's C interface
  native/cmake/            fetching and building the C libraries
  hook/build.dart          runs CMake for whichever device Flutter builds for
  lib/                     Dart classes over the C functions
android/, ios/             file pickers, "open with" and dictionary hand-off
```

## The engine

`EngineDocument` opens a file, lays it out, draws pages, and returns text with the position of every character, links, contents and metadata. It can also write the document as a PDF. It has no knowledge of books, libraries or screens, and can be used and tested from plain Dart.

MuPDF does most of the work. DjVuLibre is added to it as another document type. Formats that need rebuilding get a **reading copy** at import, next to the untouched original:

| Original | Reading copy | Made by |
| --- | --- | --- |
| MOBI, AZW, AZW3 | EPUB | libmobi |
| CBR | CBZ | libarchive |
| RTF | HTML | `lib/files/rtf.dart` |
| PostScript, EPS | PDF | Ghostscript (`rubrium_ps`, a library of its own) |

MuPDF is not modified by hand, with two exceptions that the build makes in copies of its files. Page breaks inside chapters are honoured without leaving empty pages (`html-layout.c`), and SVG drawings sized in percent, as many ebooks use for their cover, keep their shape (`svg-run.c`, `html-parse.c`). The build stops if a new MuPDF release changes those lines.

Each open document lives on its own isolate (`EngineWorker`), so drawing never blocks the interface. The page on screen comes first, then its neighbours, then counting and searching; pages that have scrolled away are skipped.

## Places in a book

A page number means nothing once the text size changes. Rubrium stores the section and the number of visible characters before the place. Pages without text share the position of the text after them, so the number of such pages in between is stored as well. Highlights use the same positions. In documents with fixed pages, the section is the page.

## Storage

Everything is in the app's private folder:

```
library/rubrium.sqlite     books, marks, sessions, shelves, conversions, preferences
library/books/<id>/        original file, reading copy, cover
library/converted/         PDFs
library/fonts/             typefaces, unpacked for the engine
```

A file is copied to a scratch folder, checked and read there, and only then moved into place together with its database row. A failed import leaves nothing behind, and leftovers from a crash are removed at the next start. Duplicates are found by SHA-256.

## Conversion

`ConversionQueue` runs one job at a time and records each in the database. The engine writes to a `.part` file that is reopened and checked, then renamed. Jobs that were running when the app closed are marked as interrupted at the next start.

## Platform code

`FileBridge` (Kotlin and Swift, about 200 lines each) wraps the system's pickers. Files arrive as private copies and leave through the save dialog, which is why no storage permission is needed.
