import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

class PickedFile {
  const PickedFile(this.file, this.name, {this.deviceFull = false});

  /// Has an empty path if the file could not be fetched.
  final File file;
  final String name;

  /// Whether it could not be fetched for lack of storage.
  final bool deviceFull;
}

class OutputFolder {
  const OutputFolder(this.uri, this.name);
  final String uri;
  final String name;
}

/// System pickers and hand-offs. Files arrive as private copies in the cache,
/// so Rubrium never needs permission to browse the device's storage.
class PlatformFiles {
  PlatformFiles() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'opened') _opened.add(_files(call.arguments));
    });
  }

  static const _channel = MethodChannel('rubrium/files');
  final _opened = StreamController<List<PickedFile>>.broadcast();

  /// Files sent to Rubrium by other apps while it is running.
  Stream<List<PickedFile>> get opened => _opened.stream;

  /// Files that launched the app, handed over once.
  Future<List<PickedFile>> takeLaunchFiles() async => _files(await _channel.invokeMethod('takeLaunchFiles'));

  Future<List<PickedFile>> pick() async => _files(await _channel.invokeMethod('pick'));

  /// Lets the reader choose where to save a copy. False if they back out.
  Future<bool> saveAs(File file, String name) async => await _channel.invokeMethod<bool>('saveAs', {'path': file.path, 'name': name}) ?? false;

  Future<OutputFolder?> pickFolder() async {
    final result = await _channel.invokeMapMethod<String, String>('pickFolder');
    return result == null ? null : OutputFolder(result['uri']!, result['name']!);
  }

  Future<void> saveToFolder(File file, String name, OutputFolder folder) =>
      _channel.invokeMethod('saveToFolder', {'path': file.path, 'name': name, 'folder': folder.uri});

  /// Opens the system dictionary. False if the device has none.
  Future<bool> define(String text) async => await _channel.invokeMethod<bool>('define', {'text': text}) ?? false;

  static List<PickedFile> _files(Object? raw) => [
    for (final item in (raw as List?) ?? const [])
      PickedFile(File((item as Map)['path'] as String), item['name'] as String, deviceFull: item['full'] == 'true'),
  ];
}
