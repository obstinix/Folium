import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:rubrium_engine/rubrium_engine.dart';
import 'package:path/path.dart' as p;

import '../core/failure.dart';
import '../core/format.dart';
import '../metadata/book_metadata.dart';
import '../metadata/extractors.dart';
import '../reader/engine_worker.dart';
import '../storage/database.dart';
import '../storage/library_files.dart';
import 'reading_copy.dart';
import 'sniffer.dart';

sealed class ImportResult {
  const ImportResult(this.name);
  final String name;
}

class Imported extends ImportResult {
  const Imported(super.name, this.book);
  final Book book;
}

class AlreadyOwned extends ImportResult {
  const AlreadyOwned(super.name, this.book);
  final Book book;
}

class ImportFailed extends ImportResult {
  const ImportFailed(super.name, this.failure);
  final Failure failure;
}

/// Brings one file into the library: identify, de-duplicate, copy, prepare a
/// reading copy, read metadata, make a cover, then record it. A failure at any
/// step leaves nothing behind.
class Importer {
  Importer(this.database, this.files);

  final AppDatabase database;
  final LibraryFiles files;

  /// Imports [source]. With [consume] the file is moved instead of copied.
  Future<ImportResult> import(File source, {String? name, bool consume = false}) async {
    final fileName = name ?? p.basename(source.path);
    final id = _newId();
    final folder = files.bookFolder(id);
    try {
      final format = await detectOrThrow(source, fileName);
      final path = source.path;
      final checksum = await Isolate.run(() async => (await sha256.bind(File(path).openRead()).first).toString());
      final existing = await (database.select(database.books)..where((b) => b.checksum.equals(checksum))).getSingleOrNull();
      if (existing != null) {
        if (consume) await _discard(source);
        return AlreadyOwned(fileName, existing);
      }

      await folder.create(recursive: true);
      final original = File(p.join(folder.path, 'original.${format.extensions.first}'));
      await _place(source, original, move: consume);

      var reading = original;
      var known = const BookMetadata();
      final copy = format.copy;
      if (copy != null) {
        reading = File(p.join(folder.path, 'reading.${copy.extension}'));
        known = await buildReadingCopy(copy, original, reading);
      }

      final kind = format.engineKind, readingPath = reading.path;
      known = known.or(await Isolate.run(() => readContainerMetadata(format, readingPath)));

      // Work inside the engine cannot be interrupted, only left behind.
      final probe = await _probe(readingPath, kind, known.cover).timeout(_patience, onTimeout: () => throw const Failure('This file takes too long to open.'));
      final meta = known.or(probe.metadata);
      final cover = await _saveCover(folder, probe.cover);
      final title = meta.title ?? titleFromFileName(fileName);

      final book = await database
          .into(database.books)
          .insertReturning(
            BooksCompanion.insert(
              id: id,
              title: title,
              sortTitle: sortKey(title),
              author: Value(meta.author),
              publisher: Value(meta.publisher),
              published: Value(meta.published),
              language: Value(meta.language),
              isbn: Value(meta.isbn),
              description: Value(meta.description),
              format: format.name,
              fileName: fileName,
              filePath: files.relative(original.path),
              readingPath: Value(copy == null ? null : files.relative(reading.path)),
              coverPath: Value(cover == null ? null : files.relative(cover.path)),
              coverAspect: Value(probe.aspect),
              sizeBytes: await original.length(),
              checksum: checksum,
              reflowable: probe.reflowable,
              pageCount: Value(probe.pageCount),
              addedAt: DateTime.now(),
            ),
          );
      return Imported(fileName, book);
    } catch (error) {
      if (await folder.exists()) await folder.delete(recursive: true);
      if (consume) await _discard(source);
      return ImportFailed(fileName, Failure.from(error));
    }
  }

  Future<BookFormat> detectOrThrow(File file, String name) async {
    if (await file.length() == 0) throw const Failure('This file is empty.');
    final format = await detectFormat(file, name);
    if (format == null) throw const Failure('Rubrium does not support this type of file.');
    return format;
  }

  Future<_Probe> _probe(String path, String kind, Uint8List? embeddedCover) async {
    final EngineWorker worker;
    try {
      worker = await EngineWorker.open(path, kind);
    } on EngineException catch (error) {
      // A locked PDF still belongs on the shelf; it asks for its password on opening.
      if (error.failure == EngineFailure.password) return const _Probe();
      rethrow;
    }
    try {
      final (reflowable, pages, meta) = await worker.run((doc) {
        final flows = doc.isReflowable;
        if (flows) doc.layout(const PageLayout(width: 400, height: 600, fontSize: 15));
        final info = doc.metadata();
        var pages = 0;
        if (flows) {
          // Laying out the first chapter proves the book is readable.
          if (doc.chapterCount == 0) throw const EngineException(EngineFailure.empty);
          doc.pageCount(0);
        } else {
          pages = doc.pageCount(0);
          if (pages == 0) throw const EngineException(EngineFailure.empty);
        }
        return (flows, flows ? null : pages, info);
      });
      final embedded = embeddedCover == null ? null : await _decode(embeddedCover);
      final cover = embedded ?? await _renderFirstPage(worker);
      return _Probe(
        reflowable: reflowable,
        pageCount: pages,
        cover: cover,
        aspect: cover == null ? 0.68 : (cover.width / cover.height).clamp(0.4, 1.6),
        metadata: BookMetadata(
          title: cleanText(meta['title']),
          author: cleanText(meta['author']),
          published: RegExp(r'\d{4}').firstMatch(meta['date'] ?? '')?.group(0),
        ),
      );
    } finally {
      await worker.close();
    }
  }

  static const _coverWidth = 480;
  static const _coverDots = 100e6;
  static const _patience = Duration(minutes: 3);

  Future<ui.Image?> _decode(Uint8List bytes) async {
    try {
      final descriptor = await ui.ImageDescriptor.encoded(await ui.ImmutableBuffer.fromUint8List(bytes));
      // A few bytes can claim a picture that does not fit into memory.
      if (descriptor.width * descriptor.height > _coverDots) return null;
      final codec = await descriptor.instantiateCodec(targetWidth: _coverWidth);
      final image = (await codec.getNextFrame()).image;
      codec.dispose();
      descriptor.dispose();
      return image.width < 40 || image.height < 40 ? null : image;
    } catch (_) {
      return null;
    }
  }

  Future<ui.Image?> _renderFirstPage(EngineWorker worker) async {
    try {
      final page = await worker.run((doc) {
        final (w, h) = doc.pageSize(0, 0);
        final height = (h * _coverWidth / w).round().clamp(1, 2000);
        return doc.render(0, 0, scale: _coverWidth / w, x: 0, y: 0, width: _coverWidth, height: height);
      });
      final done = Completer<ui.Image>();
      ui.decodeImageFromPixels(page.rgba, page.width, page.height, ui.PixelFormat.rgba8888, done.complete);
      return await done.future;
    } on EngineException {
      return null;
    }
  }

  Future<File?> _saveCover(Directory folder, ui.Image? image) async {
    if (image == null) return null;
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (data == null) return null;
    final file = File(p.join(folder.path, 'cover.png'));
    await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
    return file;
  }

  Future<void> _place(File source, File target, {required bool move}) async {
    if (move) {
      try {
        await source.rename(target.path);
        return;
      } on FileSystemException {
        // Different volume: fall through to a copy.
      }
    }
    await source.copy(target.path);
    if (move) await _discard(source);
  }

  Future<void> _discard(File file) async {
    try {
      await file.delete();
    } on FileSystemException {
      // It lives in the cache, which the system clears.
    }
  }

  static final _random = Random.secure();
  static String _newId() => [for (var i = 0; i < 16; i++) _random.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
}

class _Probe {
  const _Probe({this.reflowable = false, this.pageCount, this.cover, this.aspect = 0.68, this.metadata = const BookMetadata()});
  final bool reflowable;
  final int? pageCount;
  final ui.Image? cover;
  final double aspect;
  final BookMetadata metadata;
}
