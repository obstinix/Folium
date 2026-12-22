import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';

import '../core/format.dart';

/// Works out what a file really is. Contents win over the extension, because
/// comics and Kindle books are so often saved under the wrong name.
Future<BookFormat?> detectFormat(File file, String name) async {
  final dot = name.lastIndexOf('.');
  final claimed = dot < 0 ? null : BookFormat.fromExtension(name.substring(dot + 1));
  final handle = await file.open();
  final Uint8List head;
  try {
    head = await handle.read(4096);
  } finally {
    await handle.close();
  }
  if (head.length < 4) return null;
  final ascii = latin1.decode(head);

  if (ascii.substring(0, ascii.length.clamp(0, 1024)).contains('%PDF-')) return BookFormat.pdf;
  if (ascii.startsWith('AT&TFORM')) return BookFormat.djvu;
  if (ascii.startsWith('Rar!')) return BookFormat.cbr;
  if (ascii.startsWith(r'{\rtf')) return BookFormat.rtf;
  if (ascii.startsWith('%!') || ascii.startsWith('\x04%!') || _startsWith(head, [0xC5, 0xD0, 0xD3, 0xC6])) return BookFormat.ps;
  if (head.length > 68) {
    final type = ascii.substring(60, 68);
    if (type == 'BOOKMOBI' || type == 'TEXtREAd') {
      return const {BookFormat.azw, BookFormat.azw3, BookFormat.mobi}.contains(claimed) ? claimed : BookFormat.mobi;
    }
  }
  if (_startsWith(head, [0x50, 0x4B, 3, 4])) return _detectZip(file, claimed);
  if (_startsWith(head, [0x37, 0x7A, 0xBC, 0xAF]) && claimed != null && claimed.isComic) return BookFormat.cbr;
  if (ascii.contains('<FictionBook') || (claimed == BookFormat.fb2 && ascii.contains('<?xml'))) return BookFormat.fb2;
  if (_startsWith(head, [0xFF, 0xFE]) && claimed == BookFormat.fb2) return BookFormat.fb2;
  return null;
}

bool _startsWith(Uint8List data, List<int> magic) {
  for (var i = 0; i < magic.length; i++) {
    if (data[i] != magic[i]) return false;
  }
  return true;
}

BookFormat? _detectZip(File file, BookFormat? claimed) {
  final input = InputFileStream(file.path);
  try {
    final directory = ZipDirectory()..read(input);
    final lower = [for (final header in directory.fileHeaders) header.filename.toLowerCase()];
    if (lower.contains('meta-inf/container.xml')) return BookFormat.epub;
    if (lower.any((n) => n.endsWith('.fdseq'))) return claimed == BookFormat.oxps ? BookFormat.oxps : BookFormat.xps;
    if (lower.any((n) => RegExp(r'\.(jpe?g|png|gif|webp|bmp|jp2|tiff?)$').hasMatch(n))) return BookFormat.cbz;
    return null;
  } catch (_) {
    // Too damaged to list. Let the engine try, and explain if it cannot.
    return claimed;
  } finally {
    input.closeSync();
  }
}
