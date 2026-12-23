import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:path/path.dart' as p;

import '../files/importer.dart';
import '../files/platform.dart';
import '../reader/reading_style.dart';
import '../storage/database.dart';
import '../storage/library_files.dart';

final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError('set in main'));
final libraryFilesProvider = Provider<LibraryFiles>((ref) => throw UnimplementedError('set in main'));
final initialPreferencesProvider = Provider<Map<String, String>>((ref) => const {});

/// Whether the library was damaged and has just been rebuilt.
final libraryRepairedProvider = Provider<bool>((ref) => false);
final platformFilesProvider = Provider<PlatformFiles>((ref) => PlatformFiles());
final importerProvider = Provider<Importer>((ref) => Importer(ref.watch(databaseProvider), ref.watch(libraryFilesProvider)));

/// Small values that must survive a restart.
class PreferenceStore {
  PreferenceStore(this._db);
  final AppDatabase _db;

  static Future<Map<String, String>> readAll(AppDatabase db) async => {for (final row in await db.select(db.preferences).get()) row.key: row.value};

  Future<void> write(String key, String value) => _db.into(_db.preferences).insertOnConflictUpdate(PreferencesCompanion.insert(key: key, value: value));
}

final preferenceStoreProvider = Provider<PreferenceStore>((ref) => PreferenceStore(ref.watch(databaseProvider)));

class ReadingStyleNotifier extends Notifier<ReadingStyle> {
  Timer? _save;

  @override
  ReadingStyle build() {
    ref.onDispose(() => _save?.cancel());
    return ReadingStyle.decode(ref.read(initialPreferencesProvider)['reading_style']);
  }

  void update(ReadingStyle Function(ReadingStyle) change) {
    state = change(state);
    _save?.cancel();
    _save = Timer(const Duration(milliseconds: 250), () => ref.read(preferenceStoreProvider).write('reading_style', state.encode()));
  }
}

final readingStyleProvider = NotifierProvider<ReadingStyleNotifier, ReadingStyle>(ReadingStyleNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.values.asNameMap()[ref.read(initialPreferencesProvider)['theme_mode']] ?? ThemeMode.system;

  void set(ThemeMode mode) {
    state = mode;
    ref.read(preferenceStoreProvider).write('theme_mode', mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

/// Unpacks the bundled reading fonts to a folder the native engine can read.
Future<void> installFonts(LibraryFiles files) async {
  const version = '1';
  final stamp = files.resolve('fonts/.version');
  if (await stamp.exists() && await stamp.readAsString() == version) return;
  await files.fonts.create(recursive: true);
  for (final family in BookFont.values) {
    final extension = family == BookFont.openDyslexic ? 'otf' : 'ttf';
    for (final style in ['Regular', 'Bold', 'Italic', 'BoldItalic']) {
      final name = '${family.family}-$style.$extension';
      final data = await rootBundle.load('assets/fonts/$name');
      await files.resolve(p.posix.join('fonts', name)).writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
    }
  }
  await stamp.writeAsString(version, flush: true);
}
