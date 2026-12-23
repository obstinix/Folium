# Releasing

1. Update `version` in `pubspec.yaml` (`1.0.1+2`: the number after `+` must rise with each store upload). It is the only place; the app reads it from there.
2. In `CHANGELOG.md`, give the version its date: `## 1.0.1 – 2027-01-15`.
3. Look for new advisories about the C libraries, and note the result in `REVIEWED` in `tool/check_vulnerabilities.py`. Good places: [MuPDF](https://mupdf.com/releases/cve), [Ghostscript](https://ghostscript.com/releases/cve/index.html), and Debian's tracker for [MuPDF](https://security-tracker.debian.org/tracker/source-package/mupdf), [DjVuLibre](https://security-tracker.debian.org/tracker/source-package/djvulibre), [libarchive](https://security-tracker.debian.org/tracker/source-package/libarchive) and [Ghostscript](https://security-tracker.debian.org/tracker/source-package/ghostscript). libmobi announces its own on [GitHub](https://github.com/bfabiszewski/libmobi/releases). The Dart and Android libraries are checked by the script itself.
4. Install a release build over the previous version, and open a book that was being read before.
5. On GitHub, open *Actions › Release* and choose *Run workflow*. It repeats every check, builds the signed packages, and prepares a **draft** with the APKs, checksums, a build report and the source archives of the C libraries. If a check fails, there is no draft.
6. Read the draft, download an APK from it and try it on a phone. Then publish it. Publishing creates the tag `v1.0.1`, which is also the source offer the AGPL requires. The source archives belong to it: the build downloads them from other people's sites, and if one disappeared, the tag alone would no longer be the complete source.

The bundle for Google Play is under *Artifacts* on the page of the workflow run. Nothing is uploaded to a store.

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

### Secrets for GitHub

The release workflow reads the key from four secrets. Create them under *Settings › Environments › release*, where you can also demand your approval for every run:

| Secret | Contents |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | the key file as text; see below |
| `ANDROID_STORE_PASSWORD` | the password of the key file |
| `ANDROID_KEY_ALIAS` | `rubrium` |
| `ANDROID_KEY_PASSWORD` | the password of the key, usually the same |

This puts the key file on the clipboard as text, in PowerShell:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\keys\rubrium-upload.jks")) | Set-Clipboard
```

Leave backslashes out of the passwords: the file they are written to gives them a meaning of its own.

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

### Developer verification

Google is introducing a rule that apps can only be installed the usual way on certified Android devices if their developer has registered. It also applies to APKs from GitHub. As of December 2026 it is enforced for some app stores in Brazil, Indonesia, Singapore and Thailand; it is announced for the whole world and all apps in the course of 2027. Installing over `adb` stays free, and people can allow unregistered apps through a longer procedure in the system settings.

There are two ways to register. With a Google Play Console account, everything is done there, for copies outside the store too. Without one, there is the Android Developer Console: a full account costs 25 US dollars once and asks for proof of identity, and a free one without proof of identity is limited to 50 devices. In both cases the application ID `io.github.obstinix.rubrium` is registered together with the key that signs the APKs. [Current rules](https://developer.android.com/developer-verification/guides).

## iOS

Open `ios/Runner.xcworkspace`, choose your team under *Signing & Capabilities*, and run `flutter build ipa`. The app needs iOS 15. Read the App Store section of [licensing.md](licensing.md) first.

The app contacts no server and collects nothing, which is what the privacy label asks about. For the export questions: the only encryption in the app is the decryption of PDF files whose password the reader types in.
