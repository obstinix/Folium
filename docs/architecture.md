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

MuPDF is not modified by hand, with these exceptions that the build makes in copies of its files:

- Page breaks inside chapters are honoured without leaving empty pages (`html-layout.c`).
- SVG drawings sized in percent, as many ebooks use for their cover, keep their shape (`svg-run.c`, `html-parse.c`). One that holds only a picture is replaced by the picture.
- Font sizes in `px`, `pt` and `rem` are shares of the size the reader chose (`css-apply.c`, `html-layout.c`).
- `!important` outranks a style on the element itself, as in CSS, so the reader's colours, font and spacing hold (`css-apply.c`).
- Words are split at line ends by the language in `xml:lang` too, never beside an apostrophe, never with fewer than three letters after the hyphen, and not in centred lines (`html-parse.c`, `hyphen.c`).

A font that is not on the device but may be replaced by any serif becomes Literata. The build stops if a new MuPDF release changes the corrected lines.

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

The database is checked at every start (`lib/start.dart`). If it is damaged or missing, whatever can still be read moves to a new one, and books without a record are imported again from their original files. If the library cannot be opened at all, for example because the device is full, a screen says so and offers to try again.

## Conversion

`ConversionQueue` runs one job at a time and records each in the database. The engine writes to a `.part` file that is reopened and checked, then renamed. Jobs that were running when the app closed are marked as interrupted at the next start.

## Platform code

`FileBridge` (Kotlin and Swift, about 200 lines each) wraps the system's pickers. Files arrive as private copies and leave through the save dialog, which is why no storage permission is needed.

## Things worth knowing

- Positions in Kindle, comic, RTF and PostScript books refer to the reading copy, not to the original. A change in how copies are made moves the marks in books already in a library.
- Every MuPDF context comes from `rubrium_new_context`. It sets the lock that MuPDF's text shaper needs as soon as two books are open on different threads, and the limit on memory.
- Waiting for DjVuLibre always has a limit (`pump` in `rubrium_djvu.c`): for some damaged files the answer never comes.
- `fz_try` in the engine uses `setjmp`. A local variable changed inside and read afterwards needs `fz_var`, or the value can be lost in release builds.
- `flutter test` rewrites `GeneratedPluginRegistrant.java` with the test plugins. A release build running at the same moment then fails; run it alone.
- Functions passed to an isolate must be top-level, or they drag the whole screen along with them.
- Widget tests that touch the database run inside `tester.runAsync`; under the fake clock they hang.
- When MuPDF or DjVuLibre is updated, the build stops if the lines corrected in one of their files have changed. Check the corrections again, and for MuPDF raise `_layoutRevision`. Most of those for DjVuLibre are upstream fixes from after 3.5.30 and can go once a release has them.
- Several plugins still apply the old Kotlin Gradle plugin, and `flutter_tts` has no Swift Package Manager support. Both only cause warnings with Flutter 3.50.
