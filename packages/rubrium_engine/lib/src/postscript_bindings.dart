// Hand-written bindings for native/src/rubrium_ps.h.
import 'dart:ffi';

import 'package:ffi/ffi.dart';

@Native<Int32 Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Int32, Pointer<Utf8>, Int32)>(symbol: 'fp_postscript_to_pdf')
external int fpPostscriptToPdf(Pointer<Utf8> input, Pointer<Utf8> output, Pointer<Utf8> tempDir, int maxSeconds, Pointer<Utf8> message, int size);
