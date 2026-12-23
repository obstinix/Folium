# Licensing

Rubrium's own code is under the **GNU Affero General Public License, version 3** (AGPL-3.0). This page lists what it is built from and what follows from that. It is a summary by the developers, not legal advice.

## Document engine (compiled into the app)

| Component | Version | Licence | Linked as |
| --- | --- | --- | --- |
| [MuPDF](https://mupdf.com) | 1.28.7 | AGPL-3.0 or later, or commercial from Artifex | `rubrium_engine` |
| [DjVuLibre](https://djvu.sourceforge.net) | 3.5.30 | GPL-2.0 or later | `rubrium_engine` |
| [libmobi](https://github.com/bfabiszewski/libmobi) | 0.12 | LGPL-3.0 or later | `rubrium_engine`, statically |
| [libarchive](https://libarchive.org) | 3.8.12 | BSD 2-clause; some files BSD-style or public domain | `rubrium_engine` |
| [Ghostscript](https://ghostscript.com) | 10.08.1 | AGPL-3.0 or later, or commercial from Artifex | `rubrium_ps` |

MuPDF and Ghostscript bring their own copies of FreeType (FTL or GPL-2), HarfBuzz (MIT), libjpeg (IJG), Little CMS (MIT), zlib (zlib), jbig2dec (AGPL-3.0), OpenJPEG (BSD), Brotli (MIT), gumbo (Apache-2.0) and cmark-gfm (BSD and MIT). Their notices are in `assets/licences`.

**Changes.** The build corrects three MuPDF files, `source/html/html-layout.c`, `source/html/html-parse.c` and `source/svg/svg-run.c`; the changes are written out in `packages/rubrium_engine/native/CMakeLists.txt`. The other libraries are unchanged, but built with parts switched off: libmobi without decryption, Ghostscript with PostScript input and PDF output only and without `%pipe%`. It also corrects nine files of DjVuLibre: `DjVuText.cpp`, `MMRDecoder.cpp`, `DjVuDocument.cpp`, `DjVuFile.cpp`, `IW44Image.cpp`, `JPEGDecoder.cpp`, `JB2Image.cpp`, `DjVuMessageLite.cpp` and `GURL.cpp`. These changes are in [`djvulibre_corrections.cmake`](../packages/rubrium_engine/native/cmake/djvulibre_corrections.cmake): security fixes that the project has made but not released yet, and limits on the size of pictures.

## Fonts and character maps

| Component | Licence |
| --- | --- |
| Literata, Vollkorn, Atkinson Hyperlegible Next, OpenDyslexic | SIL Open Font License 1.1 |
| Fallback fonts inside MuPDF: Noto, Charis SIL | SIL OFL 1.1 |
| Fallback fonts inside MuPDF: Droid Sans Fallback | Apache-2.0 |
| Base fonts inside MuPDF and Ghostscript: URW++ | AGPL-3.0 with a font exception |
| Adobe CMap resources | BSD 3-clause |

## Dart and Flutter packages

| Licence | Packages |
| --- | --- |
| BSD 3-clause | Flutter, material_ui, path_provider, path, crypto, intl, collection, share_plus, wakelock_plus, url_launcher, ffi, hooks, code_assets |
| MIT | flutter_riverpod, drift, sqlite3, archive, xml, flutter_tts, screen_brightness |
| Apache-2.0 | clock, material_color_utilities, sky_engine |
| Public domain | SQLite itself |

The app shows every notice under *Settings › Licences*. `test/ui_test.dart` fails if one of the main entries is missing.

## Android libraries

The Android app also contains AndroidX, the Kotlin standard library, kotlinx.coroutines, JetBrains annotations, Guava's ListenableFuture, JSpecify and ReLinker. All 45 are under the Apache License 2.0, which may be combined with version 3 of the GPL and AGPL. This was read from the metadata of each library in the release build. To list them again:

```sh
cd android && ./gradlew :app:dependencies --configuration releaseRuntimeClasspath -Plocal-test=true
```

## What the licence asks of you

- **Passing the app on**, changed or not: give recipients the complete source of that exact version under the AGPL, including build scripts, and keep the notices. A link to a public repository with a tag for the release does this, as long as the source archives that the build downloads are attached to that release as well. Rubrium's settings link to the source; a fork must point that link at its own.
- **Offering it over a network**: the AGPL also gives users of a modified network service the right to its source. Rubrium has no service, but a fork might.
- **Closed-source use** is not possible under these terms. It would need commercial licences from Artifex for MuPDF *and* Ghostscript, a replacement for DjVuLibre (GPL only), libmobi as a replaceable library, and permission from Rubrium's own contributors.

## App stores

- **Google Play, F-Droid:** no known conflict. F-Droid builds from source and will need the engine's downloads declared.
- **Apple App Store:** unsettled. The store's terms put limits on users that the GPL family does not allow to be added, and GPL apps have been removed after complaints by copyright holders. Rubrium's authors can permit it for their own code, but not for DjVuLibre, libmobi, MuPDF or Ghostscript. Before publishing there, get legal advice, and either permission or commercial licences from Artifex, and leave out or replace DjVuLibre. Building for your own devices is not affected.
