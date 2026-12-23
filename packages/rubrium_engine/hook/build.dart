// Builds the native engine with CMake for whichever target Dart asks for.
import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';

import 'ghostscript_resources.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) return;
    final code = input.config.code;
    final native = input.packageRoot.resolve('native/');
    // One folder per target, shared between configurations, so that Ninja only
    // rebuilds what changed.
    final variant = code.targetOS == OS.iOS ? '-${code.iOS.targetSdk.type}' : '';
    final buildDir = Directory.fromUri(input.outputDirectoryShared.resolve('${code.targetOS}-${code.targetArchitecture}$variant/'));
    await buildDir.create(recursive: true);

    final tools = _findTools();
    final configure = <String>[
      '-S',
      native.toFilePath(),
      '-B',
      buildDir.path,
      '-G',
      'Ninja',
      '-DCMAKE_MAKE_PROGRAM=${tools.ninja.replaceAll(r'\', '/')}',
      '-DCMAKE_BUILD_TYPE=Release',
      ..._targetFlags(code),
    ];
    await _run(tools.cmake, configure);
    packGhostscriptResources(
      File('${buildDir.path}/ghostscript.path').readAsStringSync(),
      File('${buildDir.path}/ghostscript_resources.bin'),
    );
    await _run(tools.ninja, ['-C', buildDir.path, 'rubrium_engine', 'rubrium_ps']);

    final extension = switch (code.targetOS) {
      OS.windows => 'dll',
      OS.iOS || OS.macOS => 'dylib',
      _ => 'so',
    };
    for (final (library, bindings) in [('rubrium_engine', 'bindings'), ('rubrium_ps', 'postscript_bindings')]) {
      output.assets.code.add(
        CodeAsset(
          package: input.packageName,
          name: 'src/$bindings.dart',
          linkMode: DynamicLoadingBundled(),
          file: buildDir.uri.resolve('lib$library.$extension'),
        ),
      );
    }
    output.dependencies.addAll([
      native.resolve('CMakeLists.txt'),
      for (final folder in ['cmake/', 'ghostscript/', 'src/'])
        for (final file in Directory.fromUri(native.resolve(folder)).listSync()) file.uri,
    ]);
  });
}

List<String> _targetFlags(CodeConfig code) {
  switch (code.targetOS) {
    case OS.android:
      final ndk = _findNdk(code);
      final abi = switch (code.targetArchitecture) {
        Architecture.arm64 => 'arm64-v8a',
        Architecture.arm => 'armeabi-v7a',
        Architecture.x64 => 'x86_64',
        final other => throw UnsupportedError('Android $other is not supported'),
      };
      return [
        '-DCMAKE_TOOLCHAIN_FILE=$ndk/build/cmake/android.toolchain.cmake',
        '-DANDROID_ABI=$abi',
        '-DANDROID_PLATFORM=android-${code.android.targetNdkApi}',
        '-DANDROID_STL=c++_static',
      ];
    case OS.iOS:
      return [
        '-DCMAKE_SYSTEM_NAME=iOS',
        '-DCMAKE_OSX_SYSROOT=${code.iOS.targetSdk == IOSSdk.iPhoneOS ? 'iphoneos' : 'iphonesimulator'}',
        '-DCMAKE_OSX_ARCHITECTURES=${code.targetArchitecture == Architecture.arm64 ? 'arm64' : 'x86_64'}',
        '-DCMAKE_OSX_DEPLOYMENT_TARGET=${code.iOS.deploymentVersion.major}.${code.iOS.deploymentVersion.minor}',
        // Checks for functions must link, so they need plain programs, not app bundles.
        '-DCMAKE_MACOSX_BUNDLE=OFF',
      ];
    case OS.macOS:
      return ['-DCMAKE_OSX_ARCHITECTURES=${code.targetArchitecture == Architecture.arm64 ? 'arm64' : 'x86_64'}'];
    case OS.windows:
      final clang = _which('clang') ?? (throw StateError('Desktop tests on Windows need llvm-mingw clang on PATH.'));
      final bin = File(clang).parent.path.replaceAll(r'\', '/');
      return ['-DCMAKE_C_COMPILER=$bin/clang.exe', '-DCMAKE_CXX_COMPILER=$bin/clang++.exe'];
    default:
      return const [];
  }
}

/// The same as `ndkVersion` in android/app/build.gradle.kts.
const _ndkVersion = '28.2.13676358';

/// Flutter may pass another NDK than the app is built with, when several are
/// installed. The pinned one lies next to it.
String _findNdk(CodeConfig code) {
  final found = _passedNdk(code);
  final pinned = '${Directory(found).parent.path.replaceAll(r'\', '/')}/$_ndkVersion';
  if (File('$pinned/build/cmake/android.toolchain.cmake').existsSync()) return pinned;
  throw StateError('Android NDK $_ndkVersion not found next to $found. Install it with: sdkmanager "ndk;$_ndkVersion".');
}

String _passedNdk(CodeConfig code) {
  // Flutter passes the NDK's own clang; its root is six levels above.
  final compiler = code.cCompiler?.compiler;
  if (compiler != null) {
    var dir = File.fromUri(compiler).parent;
    for (var i = 0; i < 8; i++) {
      if (File('${dir.path}/build/cmake/android.toolchain.cmake').existsSync()) {
        return dir.path.replaceAll(r'\', '/');
      }
      dir = dir.parent;
    }
  }
  throw StateError('Android NDK not found. Install it with: sdkmanager "ndk;$_ndkVersion".');
}

({String cmake, String ninja}) _findTools() {
  final exe = Platform.isWindows ? '.exe' : '';
  for (final variable in ['ANDROID_HOME', 'ANDROID_SDK_ROOT']) {
    final sdk = Platform.environment[variable];
    if (sdk == null) continue;
    final root = Directory('$sdk/cmake');
    if (!root.existsSync()) continue;
    final versions = root.listSync().whereType<Directory>().toList()..sort((a, b) => b.path.compareTo(a.path));
    for (final version in versions) {
      final cmake = '${version.path}/bin/cmake$exe';
      final ninja = '${version.path}/bin/ninja$exe';
      if (File(cmake).existsSync() && File(ninja).existsSync()) return (cmake: cmake, ninja: ninja);
    }
  }
  final cmake = _which('cmake'), ninja = _which('ninja');
  if (cmake == null || ninja == null) throw StateError('CMake 3.22+ and Ninja are required to build rubrium_engine.');
  return (cmake: cmake, ninja: ninja);
}

String? _which(String name) {
  final exe = Platform.isWindows ? '.exe' : '';
  final separator = Platform.isWindows ? ';' : ':';
  final path = Platform.environment['PATH'] ?? Platform.environment['Path'] ?? '';
  for (final dir in [...path.split(separator), '/opt/homebrew/bin', '/usr/local/bin']) {
    if (dir.isEmpty) continue;
    final file = File('$dir/$name$exe');
    if (file.existsSync()) return file.path;
  }
  return null;
}

Future<void> _run(String executable, List<String> arguments) async {
  final result = await Process.run(executable, arguments);
  if (result.exitCode != 0) {
    stderr.writeln(result.stdout);
    stderr.writeln(result.stderr);
    throw ProcessException(executable, arguments, 'exit code ${result.exitCode}', result.exitCode);
  }
}
