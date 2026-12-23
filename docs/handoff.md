# Handoff

For whoever continues this work. State of 23 December 2026, version 1.0.0+1, not released.

## Where things stand

- **Android:** complete. All thirteen formats are imported, read and converted by an automatic test on emulators with Android 7, 15 (tablet), 16 and 17, the last one with 16 KB memory pages. The main screens were checked by hand there. It has not been used on a physical phone.
- **iOS:** builds without signing, and the same automatic test passes on an iPhone simulator. Nobody has used it by hand, on a simulator or a device. See [ios.md](ios.md).
- **Tests:** 98 for the app, 55 for the engine, a [fuzz target](../packages/rubrium_engine/native/fuzz/README.md) for the native code, one device test covering every format.

## Checklist

### Implemented and tested
- [x] Import, content detection, duplicates, metadata and its correction
- [x] Library: grid, list, shelves, favourites, search, sort, filter
- [x] Reader: pages, scrolling, contents, links, search, bookmarks, highlights, notes, appearance
- [x] Places that survive layout changes and database upgrades
- [x] Conversion to PDF: batches, progress, cancelling, interruption, history, saving a copy
- [x] Sharing notes as a Markdown file
- [x] Double-tap and pinch zoom (pinching only in a simulated test, `test/pinch_test.dart`)
- [x] Small phone, phone, landscape and tablet sizes, 200 % text, light and dark
- [x] Android release build
- [x] iOS release build without signing, and every format on a simulator

### Partly done
- [ ] AZW: tested only with a MOBI file under that name
- [ ] CBR: compressed RAR5 not tested with a real comic
- [ ] Reading aloud: tried on the emulator's voice only. It goes on when the screen is off or another app is opened for a moment, but Android freezes the app once it lies under others for about ten seconds. The reading then waits, paused at its place. To go on for good, the app would need a foreground service, with the permissions `FOREGROUND_SERVICE` and `FOREGROUND_SERVICE_MEDIA_PLAYBACK`
- [ ] Word lookup: relies on an app or the system; no dictionary of its own

### Blocked from outside
- [ ] Using the iOS app by hand: needs a Mac or an iPhone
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
- Every MuPDF context comes from `rubrium_new_context`. It sets the lock that MuPDF's text shaper needs as soon as two books are open on different threads, and the limit on memory.
- Waiting for DjVuLibre always has a limit (`pump` in `rubrium_djvu.c`): for some damaged files the answer never comes.
- `fz_try` in the engine uses `setjmp`. A local variable changed inside and read afterwards needs `fz_var`, or the value can be lost in release builds.
- `flutter test` rewrites `GeneratedPluginRegistrant.java` with the test plugins. A release build running at the same moment then fails; run it alone.
- Functions passed to an isolate must be top-level, or they drag the whole screen along with them.
- Widget tests that touch the database run inside `tester.runAsync`; under the fake clock they hang.
- When MuPDF or DjVuLibre is updated, the build stops if the lines corrected in one of their files have changed. Check the corrections again, and for MuPDF raise `_layoutRevision`. Most of those for DjVuLibre are upstream fixes from after 3.5.30 and can go once a release has them.
- Several plugins still apply the old Kotlin Gradle plugin, and `flutter_tts` has no Swift Package Manager support. Both only cause warnings with Flutter 3.50.

## Next steps

1. Go through the hand checks in `ios.md` on a Mac.
2. Use the app on a real Android phone for a few days, with your own books.
3. Make a signing key, tag `v1.0.0`, and publish the APKs.
4. Add library export and import.
