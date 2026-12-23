import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Packs the PostScript interpreter's start-up files, fonts and character maps
/// into the file system Ghostscript reads from memory (see its gsiorom.h).
///
/// Ghostscript does this with a program it compiles for the build machine;
/// doing it here means no second compiler is needed.
void packGhostscriptResources(String source, File output) {
  if (output.existsSync()) return;
  final nodes = <Uint8List>[];
  void addAll(String folder) {
    final files = Directory('$source/$folder').listSync(recursive: true).whereType<File>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final file in files) {
      final name = file.path.replaceAll(r'\', '/').substring(source.length + 1);
      nodes.add(_node(name, file.readAsBytesSync()));
    }
  }

  // Looked up in order, so the start-up files come first.
  ['Resource/Init', 'Resource', 'iccprofiles'].forEach(addAll);

  final index = Uint32List(nodes.length + 1)..[0] = nodes.length;
  var offset = index.lengthInBytes;
  for (var i = 0; i < nodes.length; i++) {
    index[i + 1] = offset;
    offset += nodes[i].length;
  }
  final bytes = BytesBuilder(copy: false)..add(index.buffer.asUint8List());
  nodes.forEach(bytes.add);
  final part = File('${output.path}.part')..writeAsBytesSync(bytes.takeBytes(), flush: true);
  part.renameSync(output.path);
}

const _blockSize = 16384;

/// One file: its length with the top bit set for "compressed", a length and an
/// offset for every block, the name, then the blocks. Numbers are big-endian
/// and everything starts on a multiple of four.
Uint8List _node(String name, Uint8List content) {
  final blocks = [
    for (var at = 0; at < content.length; at += _blockSize)
      zlib.encode(Uint8List.sublistView(content, at, at + _blockSize < content.length ? at + _blockSize : content.length)),
  ];
  int padded(int length) => (length + 3) & ~3;
  final encodedName = ascii.encode(name);
  var offset = 4 + 8 * blocks.length + padded(encodedName.length + 1);
  final node = Uint8List(offset + blocks.fold(0, (sum, block) => sum + padded(block.length)));
  final data = ByteData.sublistView(node)..setUint32(0, content.length | 0x80000000);
  node.setAll(4 + 8 * blocks.length, encodedName);
  for (final (i, block) in blocks.indexed) {
    data
      ..setUint32(4 + 8 * i, block.length)
      ..setUint32(8 + 8 * i, offset);
    node.setAll(offset, block);
    offset += padded(block.length);
  }
  return node;
}
