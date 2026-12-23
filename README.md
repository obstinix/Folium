# Rubrium

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/logo-dark.svg">
  <img src="docs/images/logo-light.svg" width="360" alt="">
</picture>

**Every chapter starts in red.**

Rubrium is an offline ebook reader and library for Android and iOS. It opens thirteen document formats, remembers your place in each, and can turn them into PDF without sending anything to a server.

<p>
  <img src="docs/images/library.png" width="24%" alt="Library with covers on shelves">
  <img src="docs/images/reading.png" width="24%" alt="A page with a highlighted passage">
  <img src="docs/images/appearance.png" width="24%" alt="Page colours, text size and spacing">
  <img src="docs/images/convert.png" width="24%" alt="Several books being converted to PDF">
</p>

- **Library.** Covers or list, shelves, favourites, search, sorting, filters, duplicate detection, and details you can correct.
- **Reader.** Pages or continuous scrolling, contents, search, bookmarks, highlights in four colours, notes, reading aloud, and links with a way back.
- **Page.** Thirteen page colours and one you mix yourself, four typefaces, text size, line and paragraph spacing, margins and brightness.
- **Convert.** One book or many at once, with progress, cancelling and a history. An interrupted conversion never leaves half a file.
- **Journal.** Time spent reading, and every note in one place.
- **Private.** No account, ads or tracking. The Android app asks for no permissions, not even internet access. How documents from strangers are kept from doing harm is described in [docs/security-audit.md](docs/security-audit.md).

## Formats

| Format | Read | Search and highlight | Convert to PDF |
| --- | :-: | :-: | :-: |
| PDF | ✓ | ✓ | already PDF |
| EPUB, FB2, RTF | ✓ | ✓ | ✓ |
| MOBI, AZW, AZW3 | ✓ | ✓ | ✓ |
| XPS, OXPS | ✓ | ✓ | ✓ |
| PostScript, EPS | ✓ | ✓ | ✓ |
| DjVu | ✓ | if it has a text layer | ✓ |
| CBZ, CBR | ✓ | pictures only | ✓ |

Books with DRM cannot be opened, and Rubrium does not try to remove it. Limits and test coverage for each format are in [docs/formats.md](docs/formats.md).

## Install

There is no release to download yet. Until there is, you can build the app yourself; it needs Android 7.0 or iOS 15. The iOS app passes the same tests as the Android app, on a simulator, but nobody has used it by hand so far: [docs/ios.md](docs/ios.md).

## Build it

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer, CMake 3.22 or newer, and Ninja.

- **Android:** JDK 17, and the Android SDK with `ndk;28.2.13676358` and `cmake;3.22.1` (which includes Ninja).
- **iOS:** a Mac with Xcode, and `brew install cmake ninja`.

```sh
git clone https://github.com/obstinix/Rubrium.git
cd Rubrium
flutter pub get
flutter run
```

The first build downloads the sources of the document engine, checks them against known hashes, and compiles them. Allow several minutes. Later builds reuse the result.

Release builds:

```sh
flutter build apk --release --split-per-abi -P local-test=true   # for your own phone
flutter build apk --release --split-per-abi                      # for others; needs a signing key
flutter build ipa                                                # needs your own Apple signing
```

Signing and versions are covered in [docs/android-release.md](docs/android-release.md), the rules of Google Play in [docs/google-play-readiness.md](docs/google-play-readiness.md).

## Test it

```sh
flutter test                                  # app
cd packages/rubrium_engine && dart test        # document engine
```

Some tests read public-domain books that are not in the repository. Run `python tool/samples/get_samples.py` once to download them. [CONTRIBUTING.md](CONTRIBUTING.md) explains the rest, including running every format on a phone or simulator.

## How it works

The interface is written in Flutter, with Riverpod for state and SQLite (through Drift) for the library. Documents are handled by a C library, `rubrium_engine`, that combines MuPDF, DjVuLibre, libmobi and libarchive; a second one holds Ghostscript for PostScript. Dart calls both directly, on background isolates. [docs/architecture.md](docs/architecture.md) goes through the parts.

## Contributing

Bug reports with a sample file are the most useful thing you can send, as long as you may share the file. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Licence

Rubrium is free software under the [GNU Affero General Public License, version 3](LICENSE). MuPDF and Ghostscript, which it is built on, use the same licence. What that means for redistribution and app stores, and the licences of all other components, is in [docs/licensing.md](docs/licensing.md).
