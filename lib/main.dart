import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/state.dart';
import 'settings/settings_screen.dart';
import 'start.dart';
import 'storage/library_files.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerLicences();
  await _start();
}

Future<void> _start() async {
  try {
    final support = await getApplicationSupportDirectory(), cache = await getTemporaryDirectory();
    final files = LibraryFiles(root: Directory(p.join(support.path, 'library')), scratch: Directory(p.join(cache.path, 'scratch')));
    await installFonts(files);
    final container = await openLibrary(files);
    runApp(UncontrolledProviderScope(container: container, child: const RubriumApp()));
  } catch (error) {
    debugPrint('Could not start: $error');
    runApp(const StartFailure(onRetry: _start));
  }
}
