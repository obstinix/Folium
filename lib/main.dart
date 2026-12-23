import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'convert/conversion_service.dart';
import 'core/state.dart';
import 'settings/settings_screen.dart';
import 'storage/database.dart';
import 'storage/library_files.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerLicences();
  final support = await getApplicationSupportDirectory(), cache = await getTemporaryDirectory();
  final files = LibraryFiles(root: Directory(p.join(support.path, 'library')), scratch: Directory(p.join(cache.path, 'scratch')));
  await files.prepare();
  await installFonts(files);
  final database = AppDatabase.file(files.database);
  final container = ProviderContainer(overrides: [
    databaseProvider.overrideWithValue(database),
    libraryFilesProvider.overrideWithValue(files),
    initialPreferencesProvider.overrideWithValue(await PreferenceStore.readAll(database)),
  ]);
  await container.read(conversionQueueProvider.notifier).recover();
  await files.removeLeftovers(database);
  runApp(UncontrolledProviderScope(container: container, child: const RubriumApp()));
}
