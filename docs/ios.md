# Folium on iOS

The iOS app uses the same Dart code and the same document engine as Android. Its own parts are `ios/Runner/FileBridge.swift` (pickers, sharing, files opened from other apps, dictionary), the icons and launch screen, and the document types in `Info.plist`.

## What has been verified

| | State |
| --- | --- |
| Project configuration, document types, icons, launch screen | Written, **not verified in Xcode** |
| Engine compiled for iPhone and simulator | **Not verified** |
| App build without signing | **Not verified.** The first automatic build failed in Xcode; the cause is still unknown |
| Every format on a simulator | **Not verified** |
| Real iPhone or iPad | **Not verified** |

Development happened on Windows, without a Mac. The *Build* workflow in `.github/workflows/build.yml` builds the app on a hosted Mac and runs `integration_test` on a simulator; it prints Xcode's messages when something fails. Until it passes, treat iOS as untested.

## Trying it on a Mac

```sh
brew install cmake ninja
flutter pub get
flutter build ios --release --no-codesign
flutter test integration_test -d <simulator> --dart-define=FOLIUM_SAMPLES=/tmp/folium-samples
```

Then check by hand: importing from Files, opening a book from Mail or Files with Folium, saving a PDF to a folder, reading aloud with the screen locked, looking up a word, and rotating an iPad.
