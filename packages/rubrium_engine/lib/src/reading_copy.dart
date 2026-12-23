import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'bindings.dart';
import 'document.dart' show readText;
import 'postscript_bindings.dart';
import 'types.dart';

/// Rebuilds a DRM-free MOBI, AZW or AZW3 file as EPUB.
void kindleToEpub(String input, String output) => using((arena) {
  final message = arena<Uint8>(256).cast<Utf8>();
  final status = feKindleToEpub(input.toNativeUtf8(allocator: arena), output.toNativeUtf8(allocator: arena), message, 256);
  if (status != 0) throw EngineException.fromStatus(status, readText(message));
});

/// Repacks a RAR comic as CBZ so that pages can be opened in any order.
void rarToCbz(String input, String output, {EngineProgress? progress}) => using((arena) {
  final message = arena<Uint8>(256).cast<Utf8>();
  final status = feRarToCbz(input.toNativeUtf8(allocator: arena), output.toNativeUtf8(allocator: arena), progress?.pointer ?? nullptr, message, 256);
  if (status != 0) throw EngineException.fromStatus(status, readText(message));
});

/// Interprets a PostScript or EPS file and writes its pages as a PDF.
///
/// PostScript is a programming language: the interpreter is given no access to
/// other files and is stopped after [limit], since a program may never end.
/// Only one file can be interpreted at a time.
void postScriptToPdf(String input, String output, {required String tempDir, Duration limit = const Duration(minutes: 5)}) => using((arena) {
  const messageSize = 4096;
  final message = arena<Uint8>(messageSize).cast<Utf8>();
  final status = fpPostscriptToPdf(
    input.toNativeUtf8(allocator: arena),
    output.toNativeUtf8(allocator: arena),
    tempDir.toNativeUtf8(allocator: arena),
    limit.inSeconds,
    message,
    messageSize,
  );
  if (status == 0) return;
  if (status == 4) throw const EngineException(EngineFailure.tooLarge, 'the program writes too much');
  // The interpreter echoes text from the file, which need not be UTF-8.
  final bytes = message.cast<Uint8>().asTypedList(messageSize);
  final end = bytes.indexOf(0);
  final detail = status == 2 ? 'gave up after ${limit.inSeconds} s' : utf8.decode(bytes.sublist(0, end), allowMalformed: true);
  throw EngineException(EngineFailure.corrupt, detail);
});
