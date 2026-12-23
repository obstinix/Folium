# Contributing to Rubrium

## Reporting a problem

Say which file format, which device, and what you expected. Attach the file only if you have the right to share it. A page number helps for layout problems.

## Setting up

Follow *Build it* in the [README](README.md). Then:

```sh
python tool/samples/get_samples.py    # public-domain books, once
flutter analyze
flutter test
cd packages/rubrium_engine && dart test
```

`test/samples` holds small generated documents. `tool/samples/make_samples.py` (Pillow and reportlab) recreates them, along with `large.pdf` and `images.pdf`, which are too big to keep. `sample.xps` comes from `tool/samples/make_xps.ps1` on Windows. The CBR test also uses `abomb.cbr`, a public-domain comic from the Internet Archive; it is skipped when missing in the engine tests. Set `RUBRIUM_SAMPLES` to use another folder.

On Windows, desktop tests compile the engine with [llvm-mingw](https://github.com/mstorsjo/llvm-mingw); put its `bin` folder on `PATH`.

### On a device

`integration_test` imports, reads and converts one document of every format in the real app environment:

```sh
sh tool/samples/device_samples.sh /tmp/rubrium-samples
# Android
adb push /tmp/rubrium-samples /data/local/tmp/
flutter test integration_test --dart-define=RUBRIUM_SAMPLES=/data/local/tmp/rubrium-samples
# iOS simulator
flutter test integration_test --dart-define=RUBRIUM_SAMPLES=/tmp/rubrium-samples
```

This uninstalls Rubrium afterwards, along with its library. Do not run it on a phone you read on.

## Changing the code

- Keep rendering, conversion and interface apart: `packages/rubrium_engine` knows nothing about the app, and screens never call the engine directly. See [docs/architecture.md](docs/architecture.md).
- Interface changes follow [docs/design.md](docs/design.md). Look at the result on a small phone, a tablet, in dark mode and with large text. `test/ui_test.dart` checks that screens fit, not that they look right.
- After changing tables in `lib/storage/database.dart`, raise `schemaVersion`, add the step to `onUpgrade`, extend `test/upgrade_test.dart`, and run `dart run build_runner build`.
- After a change that lays out pages differently, raise `_layoutRevision` in `lib/reader/reader_controller.dart`.
- A new format needs a real sample, an import test, a conversion test, and a row in [docs/formats.md](docs/formats.md). Until those pass it is not listed anywhere.
- Code that removes DRM is not accepted.

New code is contributed under the AGPL, version 3.
