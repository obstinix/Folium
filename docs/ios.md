# Rubrium on iOS

The iOS app uses the same Dart code and the same document engine as Android. Its own parts are `ios/Runner/FileBridge.swift` (pickers, sharing, files opened from other apps, dictionary), the icons and launch screen, and the document types in `Info.plist`.

## What has been verified

State of 22 December 2026, on GitHub's hosted Macs with Xcode 16.4. The *Build* workflow in `.github/workflows/build.yml` repeats these checks when the code changes.

| | State |
| --- | --- |
| Engine compiled for iPhone and simulator | Verified |
| Release build for devices, without signing | Verified |
| Every format imported, read and converted on a simulator (iPhone 17 Pro) | Verified |
| Icon and the book details screen | Seen in simulator screenshots |
| Pickers, "open with", sharing, dictionary, reading aloud | Compiled, **not tried** |
| The other screens, iPad, large text | Layout covered by `test/ui_test.dart`, **not seen on iOS** |
| Real iPhone or iPad | **Not tried** |

Development happened on Windows, without a Mac, so nobody has used the iOS app by hand yet. GitHub sometimes has no free Mac and cancels the job after 15 minutes without running it; restart it with `gh run rerun <run> --failed`.

## Trying it on a Mac

```sh
brew install cmake ninja
flutter pub get
flutter build ios --release --no-codesign
sh tool/samples/device_samples.sh /tmp/rubrium-samples
flutter test integration_test -d <simulator> --dart-define=RUBRIUM_SAMPLES=/tmp/rubrium-samples
```

Then check by hand: importing from Files, opening a book from Mail or Files with Rubrium, saving a PDF to a folder, reading aloud, looking up a word, and rotating an iPad.

## Differences in the engine

- The iOS SDK has no `sys/random.h`. `native/src/ios` supplies it to MuPDF, using `arc4random_buf`.
- DjVuLibre needs CoreFoundation.
- CMake must be able to link its test programs, or libarchive picks functions iOS does not have.
