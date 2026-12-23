import 'package:material_ui/material_ui.dart';

import '../storage/database.dart';
import 'reader_screen.dart';

/// Opens [book] where it was left, or at one of its marks.
(String, Route<void>)? _open;

Future<void> openBook(BuildContext context, Book book, {Mark? at}) async {
  final navigator = Navigator.of(context), current = _open;
  // A file sent by another app can arrive while a book is open. There is only
  // ever one reader, so its place in a book cannot be overwritten by another.
  final reading = current != null && current.$2.isActive;
  if (reading) {
    navigator.popUntil((route) => route == current.$2);
    if (current.$1 == book.id && at == null) return;
  }
  final route = MaterialPageRoute<void>(
    builder: (_) => ReaderScreen(book: book, at: at),
  );
  _open = (book.id, route);
  await (reading ? navigator.pushReplacement(route) : navigator.push(route));
}
