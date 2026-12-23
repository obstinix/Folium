import 'package:flutter/foundation.dart' show debugPrint;
import 'package:rubrium_engine/rubrium_engine.dart';

/// A problem worth explaining to the reader, in plain words.
class Failure implements Exception {
  const Failure(this.message, {this.needsPassword = false});

  factory Failure.from(Object error) {
    if (error is Failure) return error;
    if (error is EngineException) {
      return switch (error.failure) {
        EngineFailure.drm => const Failure('This book is protected by DRM. Rubrium can only open DRM-free files.'),
        EngineFailure.password => const Failure('This file is locked with a password.', needsPassword: true),
        EngineFailure.corrupt => const Failure('This file is damaged or incomplete, so it could not be opened.'),
        EngineFailure.unsupported => const Failure('This file uses a feature Rubrium does not support yet.'),
        EngineFailure.empty => const Failure('There are no pages in this file.'),
        EngineFailure.cancelled => const Failure('Cancelled.'),
        EngineFailure.io => const Failure('Rubrium could not read or save the file. Check that there is free storage.'),
        EngineFailure.tooLarge => const Failure('This file is too large to be opened on this device.'),
        EngineFailure.generic => const Failure('Rubrium could not open this file.'),
      };
    }
    debugPrint('Unexpected failure: $error');
    return const Failure('Something went wrong with this file.');
  }

  final String message;
  final bool needsPassword;

  @override
  String toString() => message;
}
