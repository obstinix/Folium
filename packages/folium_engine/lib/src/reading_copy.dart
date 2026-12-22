import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'bindings.dart';
import 'types.dart';

/// Rebuilds a DRM-free MOBI, AZW or AZW3 file as EPUB.
void kindleToEpub(String input, String output) => using((arena) {
      final message = arena<Uint8>(256).cast<Utf8>();
      final status = feKindleToEpub(input.toNativeUtf8(allocator: arena), output.toNativeUtf8(allocator: arena), message, 256);
      if (status != 0) throw EngineException.fromStatus(status, message.toDartString());
    });

/// Repacks a RAR comic as CBZ so that pages can be opened in any order.
void rarToCbz(String input, String output, {EngineProgress? progress}) => using((arena) {
      final message = arena<Uint8>(256).cast<Utf8>();
      final status = feRarToCbz(input.toNativeUtf8(allocator: arena), output.toNativeUtf8(allocator: arena), progress?.pointer ?? nullptr, message, 256);
      if (status != 0) throw EngineException.fromStatus(status, message.toDartString());
    });
