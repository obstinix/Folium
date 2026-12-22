import 'package:material_ui/material_ui.dart';

import '../storage/database.dart';
import 'reader_screen.dart';

/// Opens [book] where it was left, or at one of its marks.
Future<void> openBook(BuildContext context, Book book, {Mark? at}) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ReaderScreen(book: book, at: at)));
