# Releasing

1. Update `version` in `pubspec.yaml` (`1.0.1+2`: the number after `+` must rise with each store upload). It is the only place; the app reads it from there. Move the *unreleased* notes in `CHANGELOG.md` under the version.
2. Run `flutter analyze`, `flutter test`, `dart test` in `packages/rubrium_engine`, and `integration_test` on a device.
3. Build, run `python tool/check_android.py` on the APKs and the bundle, install the release build over the previous version, and open a book that was being read before.
4. Tag the commit (`v1.0.1`) and push the tag. The tag is also the source offer the AGPL requires.
5. Attach the five archives in `packages/rubrium_engine/native/.sources/*.tar.gz` to the GitHub release. The build downloads them from other people's sites and checks their hashes; if one disappears, the tag alone would no longer be the complete source.

## Android

### The key

Create a key once and keep it, and its password, somewhere safe and outside the repository, with a copy in a second place. An app signed with a different key cannot update the old one, and nobody can restore a lost key.

```sh
keytool -genkeypair -v -keystore rubrium-upload.jks -alias rubrium -keyalg RSA -keysize 4096 -validity 10000
```

It asks for a password and your name, and writes `rubrium-upload.jks` to the current folder. Put the details in `android/key.properties`, which Git ignores:

```properties
storeFile=C:/keys/rubrium-upload.jks
storePassword=…
keyAlias=rubrium
keyPassword=…
```

**Who holds which key.** For APKs handed out on GitHub this one key is everything: it signs the app, and only the developer has it. Google Play works with two. The developer signs each upload with the *upload key*, and Google signs what people install with the *app signing key*, which it keeps (Play App Signing). A lost upload key can then be replaced through Play Console. If Google creates the app signing key, a copy from GitHub and a copy from Google Play cannot update each other. To avoid that, give Google the key used on GitHub when the app is first set up there.

### Building

```sh
flutter build appbundle                        # Google Play
flutter build apk --release --split-per-abi    # direct downloads
```

Without a complete `key.properties` these stop at once and say what is missing. To try a release build on your own device, signed with the public debug key and not fit for publishing:

```sh
flutter build apk --release --split-per-abi -P local-test=true
```

The app needs Android 7.0 (API 24), targets API 36, supports 16 KB memory pages and requests no permissions. These numbers and the NDK are pinned in `android/app/build.gradle.kts`, so that a Flutter update does not change them unnoticed. The arm64 APK is 67 MB, of which the document engine is 47 MB; Google Play compresses it further for the download.

## iOS

Open `ios/Runner.xcworkspace`, choose your team under *Signing & Capabilities*, and run `flutter build ipa`. The app needs iOS 15. Read the App Store section of [licensing.md](licensing.md) first.

The app contacts no server and collects nothing, which is what the privacy label asks about. For the export questions: the only encryption in the app is the decryption of PDF files whose password the reader types in.
