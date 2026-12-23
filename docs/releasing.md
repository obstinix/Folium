# Releasing

1. Update `version` in `pubspec.yaml` (`1.0.1+2`: the number after `+` must rise with each store upload) and `appVersion` in `lib/settings/settings_screen.dart` (a test compares the two). Move the *unreleased* notes in `CHANGELOG.md` under the version.
2. Run `flutter analyze`, `flutter test`, `dart test` in `packages/rubrium_engine`, and `integration_test` on a device.
3. Build, install the release build over the previous version, and open a book that was being read before.
4. Tag the commit (`v1.0.1`) and push the tag. The tag is also the source offer the AGPL requires.
5. Attach the five archives in `packages/rubrium_engine/native/.sources/*.tar.gz` to the GitHub release. The build downloads them from other people's sites and checks their hashes; if one disappears, the tag alone would no longer be the complete source.

## Android

Create a key once and keep it, and its password, somewhere safe and outside the repository. An app signed with a different key cannot update the old one.

```sh
keytool -genkeypair -v -keystore rubrium.jks -alias rubrium -keyalg RSA -keysize 4096 -validity 10000
```

Put the details in `android/key.properties`, which Git ignores:

```properties
storeFile=C:/keys/rubrium.jks
storePassword=…
keyAlias=rubrium
keyPassword=…
```

Without that file, release builds are signed with the debug key. They install, but stores refuse them.

```sh
flutter build appbundle                        # Google Play
flutter build apk --release --split-per-abi    # direct downloads
```

The app needs Android 7.0 (API 24), targets API 36, supports 16 KB memory pages and requests no permissions. The arm64 APK is 67 MB, of which the document engine is 47 MB; Google Play compresses it further for the download.

## iOS

Open `ios/Runner.xcworkspace`, choose your team under *Signing & Capabilities*, and run `flutter build ipa`. The app needs iOS 15. Read the App Store section of [licensing.md](licensing.md) first.

The app contacts no server and collects nothing, which is what the privacy label asks about. For the export questions: the only encryption in the app is the decryption of PDF files whose password the reader types in.
