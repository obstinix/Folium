# Handoff

For whoever continues this work. State of 22 December 2026, version 1.0.0+1, not released.

## Where things stand

- **Android:** complete. All thirteen formats are imported, read and converted by an automatic test on an Android 16 emulator, and the main screens were checked by hand there. It has not been used on a physical phone.
- **iOS:** written but never built successfully. See [ios.md](ios.md). This is the most important open item.
- **Tests:** 68 for the app, 32 for the engine, one device test covering every format.

## Checklist

### Implemented and tested
- [x] Import, content detection, duplicates, metadata and its correction
- [x] Library: grid, list, shelves, favourites, search, sort, filter
- [x] Reader: pages, scrolling, contents, links, search, bookmarks, highlights, notes, appearance
- [x] Places that survive layout changes and database upgrades
- [x] Conversion to PDF: batches, progress, cancelling, interruption, history, saving a copy
- [x] Sharing notes as a Markdown file
- [x] Small phone, phone, landscape and tablet sizes, 200 % text, light and dark
- [x] Android release build

### Partly done
- [ ] AZW: tested only with a MOBI file under that name
- [ ] CBR: compressed RAR5 not tested with a real comic
- [ ] Reading aloud: tried on the emulator's voice only
- [ ] Word lookup: relies on an app or the system; no dictionary of its own
- [ ] Pinch zoom: built, but the emulator has no second finger to check it with; double-tap zoom was checked

### Blocked from outside
- [ ] iOS build and test: needs a Mac, or a free hosted runner
- [ ] Android store release: needs a signing key made and kept by the owner
- [ ] App Store release: needs an Apple developer account and a decision on [licensing](licensing.md#app-stores)

### Not implemented
- [ ] Print Replica (`.azw4`) and KFX
- [ ] JPEG XR pictures in XPS; WMF and EMF pictures in RTF
- [ ] Text recognition for scans
- [ ] Selecting text across pages
- [ ] Conversions that continue after the system closes the app
- [ ] Backup or transfer of the library. Android's cloud backup is switched off on purpose, because the files are large and private; an export function would be the way to move to a new phone

## Things worth knowing

- Positions in Kindle, comic, RTF and PostScript books refer to the reading copy, not to the original. A change in how copies are made moves the marks in books already in a library.
- `fz_try` in the engine uses `setjmp`. A local variable changed inside and read afterwards needs `fz_var`, or the value can be lost in release builds.
- Functions passed to an isolate must be top-level, or they drag the whole screen along with them.
- Widget tests that touch the database run inside `tester.runAsync`; under the fake clock they hang.
- When MuPDF is updated, the build stops if the lines corrected in `html-layout.c` have changed. Check the correction again, then raise `_layoutRevision`.
- Several plugins still apply the old Kotlin Gradle plugin, and `flutter_tts` has no Swift Package Manager support. Both only cause warnings with Flutter 3.50.

## Next steps

1. Get the iOS job green, look at the simulator screenshots it uploads, and update `ios.md`.
2. Use the app on a real Android phone for a few days, with your own books.
3. Make a signing key, tag `v1.0.0`, and publish the APKs.
4. Add library export and import.
