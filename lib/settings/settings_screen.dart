import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/state.dart';
import '../core/theme.dart';
import '../library/library_repository.dart';
import '../library/library_screen.dart' show supportedFormatNames;
import '../reader/appearance_sheet.dart';
import '../storage/database.dart';
import '../ui/icons.dart';
import '../ui/widgets.dart';

/// The version in pubspec.yaml, without the build number.
final appVersionProvider = FutureProvider<String>((ref) async => versionIn(await rootBundle.loadString('pubspec.yaml')));

String versionIn(String pubspec) => RegExp(r'^version: *([^+\s]+)', multiLine: true).firstMatch(pubspec)!.group(1)!;

const _source = 'https://github.com/obstinix/Rubrium';

final storageProvider = FutureProvider.autoDispose<(int books, int pdfs)>((ref) async {
  ref.watch(booksProvider);
  final files = ref.watch(libraryFilesProvider);
  Future<int> sizeOf(Directory dir) async {
    var total = 0;
    if (!await dir.exists()) return 0;
    await for (final entry in dir.list(recursive: true)) {
      if (entry is File) total += await entry.length();
    }
    return total;
  }

  return (await sizeOf(Directory('${files.root.path}/books')), await sizeOf(files.converted));
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storage = ref.watch(storageProvider).value;
    final version = ref.watch(appVersionProvider).value ?? '';
    final count = (ref.watch(booksProvider).value ?? const <Book>[]).length;
    void open(Widget screen) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
    return Scaffold(
      appBar: AppBar(
        leading: GlyphButton(RubriumIcon.back, label: 'Back', onPressed: () => Navigator.pop(context)),
        title: const Text('Settings'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.only(bottom: Space.xxl),
            children: [
              const SectionLabel('App theme', padding: EdgeInsets.fromLTRB(Space.gutter, Space.s, Space.gutter, 0)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
                child: ChoiceRow(
                  options: const {ThemeMode.system: 'Automatic', ThemeMode.light: 'Light', ThemeMode.dark: 'Dark'},
                  value: ref.watch(themeModeProvider),
                  onChanged: ref.read(themeModeProvider.notifier).set,
                ),
              ),
              const SectionLabel('Reading'),
              ListTile(
                title: const Text('Page appearance'),
                subtitle: const Text('Font, size, spacing and page colours for every book'),
                trailing: const Glyph(RubriumIcon.forward, size: 18),
                onTap: () => showAppearanceSheet(context, reflowable: true),
              ),
              const SectionLabel('Storage'),
              ListTile(
                title: Text(count == 1 ? '1 book' : '$count books'),
                subtitle: Text(
                  storage == null
                      ? 'Measuring'
                      : '${fileSize(storage.$1)} in the library${storage.$2 > 0 ? ', ${fileSize(storage.$2)} in converted PDFs' : ''}',
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
                child: Text(
                  'Everything stays on this device. Rubrium has no account, no ads and no tracking, and never connects to the internet on its own.',
                  style: context.type.bodyMedium?.copyWith(color: context.colors.muted),
                ),
              ),
              const SectionLabel('About'),
              ListTile(title: Text('Rubrium $version'), subtitle: Text('Reads ${supportedFormatNames()}. Copy-protected books cannot be opened.')),
              ListTile(
                title: const Text('Source code'),
                subtitle: const Text('Free software under the GNU AGPL, version 3'),
                trailing: const Glyph(RubriumIcon.forward, size: 18),
                onTap: () => launchUrl(Uri.parse(_source), mode: LaunchMode.externalApplication),
              ),
              ListTile(
                title: const Text('Licences'),
                subtitle: const Text('The libraries and fonts Rubrium is built with'),
                trailing: const Glyph(RubriumIcon.forward, size: 18),
                onTap: () => open(LicensePage(applicationName: 'Rubrium', applicationVersion: version)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Adds the native libraries and fonts to the licence page; packages from pub
/// are listed by Flutter itself.
void registerLicences() => LicenseRegistry.addLicense(() async* {
  final entries = {
    'Rubrium': 'agpl-3.0',
    'MuPDF': 'mupdf',
    'DjVuLibre': 'djvulibre',
    'libmobi': 'libmobi',
    'libarchive': 'libarchive',
    'Ghostscript': 'ghostscript',
    'FreeType, HarfBuzz, OpenJPEG, libjpeg, zlib and others in MuPDF': 'mupdf-thirdparty',
    if (defaultTargetPlatform == TargetPlatform.android) 'AndroidX, Kotlin and other Android libraries': 'android',
    'Atkinson Hyperlegible Next': 'OFL-Atkinson',
    'Literata': 'OFL-Literata',
    'Vollkorn': 'OFL-Vollkorn',
    'OpenDyslexic': 'OFL-OpenDyslexic',
  };
  for (final MapEntry(key: name, value: file) in entries.entries) {
    final folder = file.startsWith('OFL') ? 'assets/fonts/licences' : 'assets/licences';
    try {
      yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString('$folder/$file.txt'));
    } on FlutterError {
      // Reported by the licence test, not by the reader's phone.
    }
  }
});
