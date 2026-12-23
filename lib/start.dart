// The only name for an error that crosses from the database's own isolate.
// ignore: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart';

import 'convert/conversion_service.dart';
import 'core/state.dart';
import 'core/theme.dart';
import 'storage/database.dart';
import 'storage/library_files.dart';
import 'ui/widgets.dart';

/// Opens the library and tidies up what an interrupted run left behind. If the
/// database is damaged, everything that can still be read moves to a new one.
Future<ProviderContainer> openLibrary(LibraryFiles files) async {
  await files.prepare();
  if (!await files.database.exists() && await files.hasBooks()) await files.setDatabaseAside();
  try {
    return await _open(files);
  } catch (error) {
    if (!_isDamage(error)) rethrow;
    debugPrint('The library is damaged: $error');
    await files.setDatabaseAside();
    return _open(files);
  }
}

Future<ProviderContainer> _open(LibraryFiles files) async {
  final database = AppDatabase.file(files.database);
  ProviderContainer? container;
  try {
    // Also creates or upgrades the tables.
    final check = await database.customSelect('PRAGMA quick_check(1)').getSingle();
    if (check.data.values.single != 'ok') throw _Damaged(check.data.values.single);
    final repair = await files.damaged.exists();
    if (repair) {
      final from = files.damaged.path, to = files.database.path;
      await compute(((String, String) paths) => salvage(paths.$1, paths.$2), (from, to));
      await files.returnLostBooks(database);
    }
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(database),
      libraryFilesProvider.overrideWithValue(files),
      initialPreferencesProvider.overrideWithValue(await PreferenceStore.readAll(database)),
      libraryRepairedProvider.overrideWithValue(repair),
    ]);
    await container.read(conversionQueueProvider.notifier).recover();
    await files.removeLeftovers(database);
    return container;
  } catch (_) {
    container?.dispose();
    await database.close();
    rethrow;
  }
}

class _Damaged implements Exception {
  const _Damaged(this.problem);
  final Object? problem;

  @override
  String toString() => '$problem';
}

bool _isDamage(Object error) {
  if (error is _Damaged) return true;
  final cause = error is DriftRemoteException ? error.remoteCause : error;
  return cause is SqliteException && const {SqlError.SQLITE_CORRUPT, SqlError.SQLITE_NOTADB}.contains(cause.resultCode);
}

/// Copies every row that can still be read from [damaged] into [fresh], a
/// library whose tables exist. Reading stops at a damaged page, so each table
/// is read from both ends.
void salvage(String damaged, String fresh) {
  final to = sqlite3.open(fresh), from = sqlite3.open(damaged);
  try {
    to.execute('PRAGMA foreign_keys = ON');
    for (final table in const ['books', 'shelves', 'shelf_entries', 'marks', 'sessions', 'conversions', 'preferences']) {
      for (final direction in const ['ASC', 'DESC']) {
        try {
          final rows = from.prepare('SELECT * FROM "$table" ORDER BY rowid $direction').selectCursor();
          final names = rows.columnNames;
          final insert = to.prepare('INSERT OR IGNORE INTO "$table" (${names.map((n) => '"$n"').join(', ')}) VALUES (${names.map((_) => '?').join(', ')})');
          while (rows.moveNext()) {
            try {
              insert.execute(rows.current.values);
            } on SqliteException {
              // It belongs to a book or shelf that is lost.
            }
          }
        } on SqliteException catch (error) {
          debugPrint('Could not read all of $table: $error');
        }
      }
    }
  } finally {
    from.close();
    to.close();
  }
}

/// Shown instead of the library when it cannot be opened, for example because
/// the device is full.
class StartFailure extends StatelessWidget {
  const StartFailure({super.key, required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Rubrium',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: EmptyMessage(
                  title: 'Your library could not be opened',
                  body: 'Nothing has been deleted. Check that the device has free storage, then try again.',
                  action: FilledButton(onPressed: onRetry, child: const Text('Try again')),
                ),
              ),
            ),
          ),
        ),
      );
}
