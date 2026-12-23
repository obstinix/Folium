# Security

Books come from anywhere, so Rubrium treats every document as if someone had built it to do harm. This page describes how that was checked before version 1.0.0, in December 2026, and what was found and fixed. It is a check by the developer, not an independent audit.

If you find a weakness, please open an issue that says only that, without details, and a private way to talk will be arranged.

## What protects the reader

- **No network.** The Android app does not ask for internet access, so the system refuses every connection. A document cannot send anything anywhere.
- **No permissions.** Files come and go through the system's own picker and share sheet. Other apps cannot open Rubrium's storage.
- **Links ask first.** Only web and mail addresses are opened, after showing the address, and in another app.
- **Limits.** Memory, time, unpacked size, picture size and page counts are limited, so that a small file cannot fill the memory or the storage.
- **PostScript in a box.** PostScript files are programs. Ghostscript runs them without access to other files or programs, with limits on time, memory and storage.
- **A library that repairs itself.** The database is checked at every start. If it is damaged, everything readable moves to a new one and the books return from their own files.

## How it was checked

| Method | Scope |
| --- | --- |
| Reading the code | The Dart code, the Android part, and all C code of the document engine. A second, structured review of the C code used the [c-review](https://github.com/trailofbits/skills) method with automated reviewers; every finding was then confirmed or refuted by hand |
| [Fuzzing](../packages/rubrium_engine/native/fuzz/README.md) | About 325,000 damaged documents through the engine's C interface under AddressSanitizer, on x86-64 and 32-bit x86 Android emulators. PDF, EPUB, FB2, CBZ, XPS, DjVu, HTML, Kindle and RAR; not PostScript. No memory error was found |
| Mutated files | 66,840 damaged RTF documents through Rubrium's own RTF reader |
| Attempts to break out | 17 PostScript programs that try to read, write, rename or delete files, start programs, or switch the protection off |
| Hostile documents | 13 of them, and 18 PostScript programs that try to break out, never end or take all the memory, are part of the engine's tests and run on every change |
| Damaged libraries | A test destroys every page of a library's database in turn |
| Known vulnerabilities | All Dart and Android libraries against [OSV](https://osv.dev), on every change; the C libraries against their projects' and Debian's advisories |

## What was fixed

| Problem | Effect | Fixed in |
| --- | --- | --- |
| Two books worked on at the same time shared data inside the text engine without a lock | Crash while reading one book and converting another | `97fc175` |
| No limits on memory, unpacked archives, picture sizes and PostScript memory | A small file could get the app closed or fill the storage | `97fc175` |
| A damaged database kept the app from opening, and a new one would have dropped the books | Loss of the library | `5ccc61c` |
| Files from other apps had no size limit, and rejected ones stayed in the cache | Full storage | `ce34d5d` |
| DjVuLibre 3.5.30, its newest release, lacks fixes for seven published problems, CVE-2026-145798, -145799, -146832 and -149826 to -149829 | Hanging, use of all memory, reading of files next to the document | `5079682`, by taking over the project's later fixes and adding limits |
| A book could claim any number of pages | Hanging; on 32-bit devices, writing outside a block of memory | `5ba09d1` |
| The time limit for PostScript did not cover the closing steps, and nothing limited what a program writes | An import that never ends, full storage | `5ba09d1` |
| Waiting for an answer from the DjVu decoder had no end | Hanging | `5ba09d1` |

## What this does not cover

The engine contains large libraries written by others: MuPDF, Ghostscript, DjVuLibre, libmobi and libarchive. They were tested through the interface Rubrium uses, not read line by line. All tests ran on emulators and simulators. The iOS app shares the engine and the Dart code; its own part was only read, and does not have the system-enforced ban on network access that Android offers.
