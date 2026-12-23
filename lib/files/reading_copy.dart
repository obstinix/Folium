import 'dart:io';
import 'dart:isolate';

import 'package:rubrium_engine/rubrium_engine.dart';

import '../core/failure.dart';
import '../core/format.dart';
import '../metadata/book_metadata.dart';
import 'rtf.dart';

/// Rebuilds [source] as [target], leaving the original untouched. The copy is
/// written beside its destination and renamed only once it is complete.
Future<BookMetadata> buildReadingCopy(ReadingCopy kind, File source, File target) async {
  final part = File('${target.path}.part');
  try {
    final from = source.path, to = part.path;
    final metadata = await Isolate.run(() {
      switch (kind) {
        case ReadingCopy.kindle:
          kindleToEpub(from, to);
        case ReadingCopy.comicArchive:
          rarToCbz(from, to);
        case ReadingCopy.richText:
          final RtfDocument document;
          try {
            document = convertRtf(File(from).readAsBytesSync());
          } on FormatException {
            throw const EngineException(EngineFailure.corrupt);
          }
          File(to).writeAsStringSync(document.html);
          return BookMetadata(title: cleanText(document.title), author: cleanText(document.author));
        case ReadingCopy.postScript:
          postScriptToPdf(from, to, tempDir: Directory.systemTemp.path);
      }
      return const BookMetadata();
    });
    await part.rename(target.path);
    return metadata;
  } catch (error) {
    if (await part.exists()) await part.delete();
    throw Failure.from(error);
  }
}
