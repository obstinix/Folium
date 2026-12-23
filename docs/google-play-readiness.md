# Google Play

What Google Play asks of an app like Rubrium and how the code meets it. Rules as of December 2026; read Google's pages again before a release.

| Rule | How Rubrium meets it | Look again when |
| --- | --- | --- |
| [Target API](https://support.google.com/googleplay/android-developer/answer/11926878) 36, and 37 from August 2027 | Pinned in `android/app/build.gradle.kts` | August 2027 |
| App bundle, 64-bit, 16 KB memory pages | `tool/check_android.py` checks every bundle and APK in CI | the NDK or a C library changes |
| Permissions | None. The same check fails if one appears | a plugin is added |
| [Data safety](https://support.google.com/googleplay/android-developer/answer/10787469): nothing collected, nothing shared | No internet permission. Files and text leave only when the reader shares, saves, looks up a word, opens a link or has text read aloud | any feature that hands data to another app |
| [Privacy policy](https://support.google.com/googleplay/android-developer/answer/10144311), public and reachable in the app | To be published before the first release | something in the row above changes |
| [Memory](https://support.google.com/googleplay/android-developer/answer/18852573) from 15 February 2027 | About 180 MB while reading on an emulator; Google's limit is 2 GB on a phone with 4 GB | the page cache or the converter changes |
| Code optimisation from 15 February 2027 for more than 10 MB of DEX code | 0.6 MB | |
| [Large screens](https://developer.android.com/blog/posts/google-play-adaptive-quality-standards) from April 2027: fill the screen and keep the state when it is folded, turned or resized | The layout follows the window, and the place in a book does not depend on its size (see [architecture.md](architecture.md)). `test/ui_test.dart` builds every screen in four sizes | a new screen is added |
| Screenshots of foldables from April 2027 | One each in 1:1, 4:3 and 10:16 | the interface changes |
| Accessibility | `test/ui_test.dart` and `test/screen_reader_test.dart` | |

**Pictures for the store** show only the release build, with texts that are in the public domain worldwide, not just in the United States, and with covers of our own. Books for children stay out of them, because the app is not made for children, and Google goes by what a listing appeals to.

**A new personal developer account** has to run a [closed test](https://support.google.com/googleplay/android-developer/answer/14151465) with at least 12 testers for 14 days without a break before Google opens the way to production. Google shows the [legal name, country and e-mail address](https://support.google.com/googleplay/android-developer/answer/13628312) of the developer in the store.

How to build and sign is in [android-release.md](android-release.md).
