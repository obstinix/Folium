import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rubrium_engine/rubrium_engine.dart';
import 'package:path/path.dart' as p;

import '../core/failure.dart';
import '../core/format.dart';
import '../core/state.dart';
import '../files/platform.dart';
import '../library/library_repository.dart';
import '../storage/database.dart';

enum PaperSize {
  a4('A4', 595, 842),
  letter('Letter', 612, 792),
  a5('A5', 420, 595);

  const PaperSize(this.label, this.width, this.height);
  final String label;
  final double width, height;
}

enum PrintSize {
  small('Small', 10),
  normal('Normal', 12),
  large('Large', 15);

  const PrintSize(this.label, this.points);
  final String label;
  final double points;
}

/// Page setup for books whose text flows. Fixed pages always keep their size.
class ConversionOptions {
  const ConversionOptions({this.paper = PaperSize.a4, this.print = PrintSize.normal, this.folder});
  final PaperSize paper;
  final PrintSize print;

  /// Where to save a copy as well. Null keeps the PDF in Rubrium only.
  final OutputFolder? folder;

  ConversionOptions copyWith({PaperSize? paper, PrintSize? print, OutputFolder? Function()? folder}) =>
      ConversionOptions(paper: paper ?? this.paper, print: print ?? this.print, folder: folder == null ? this.folder : folder());

  PageLayout get layout {
    final margin = (paper.width * 0.105).round();
    return PageLayout(
      width: paper.width,
      height: paper.height,
      fontSize: print.points,
      css:
          '@page{margin:${margin}px} body{font-family:"Literata",serif;line-height:1.45;margin:0} html,body{color:#000;background-color:#fff} '
          // As in the reader: an empty line between two paragraphs is space enough.
          'p+br+p{margin-top:0 !important}',
    );
  }

  String encode() =>
      jsonEncode({'paper': paper.name, 'print': print.name, if (folder != null) 'folder': folder!.uri, if (folder != null) 'folderName': folder!.name});

  static ConversionOptions decode(String? source) {
    if (source == null) return const ConversionOptions();
    final m = jsonDecode(source) as Map<String, dynamic>;
    return ConversionOptions(
      paper: PaperSize.values.asNameMap()[m['paper']] ?? PaperSize.a4,
      print: PrintSize.values.asNameMap()[m['print']] ?? PrintSize.normal,
      folder: m['folder'] == null ? null : OutputFolder(m['folder'] as String, m['folderName'] as String),
    );
  }
}

class ActiveConversion {
  const ActiveConversion(this.id, this.done, this.total);
  final int id, done, total;
  double? get fraction => total == 0 ? null : done / total;
}

/// Converts one book at a time on its own isolate. The queue lives in the
/// database, so anything the system interrupts can be picked up again.
class ConversionQueue extends Notifier<ActiveConversion?> {
  EngineProgress? _progress;
  bool _pumping = false;

  AppDatabase get _db => ref.read(databaseProvider);

  @override
  ActiveConversion? build() => null;

  /// Call once at start-up, before anything is queued.
  Future<void> recover() async {
    await (_db.update(_db.conversions)..where((c) => c.status.isInValues([ConversionStatus.running, ConversionStatus.queued]))).write(
      const ConversionsCompanion(status: Value(ConversionStatus.interrupted)),
    );
    final folder = ref.read(libraryFilesProvider).converted;
    if (!await folder.exists()) return;
    await for (final entry in folder.list()) {
      if (entry is File && entry.path.endsWith('.part')) await entry.delete();
    }
  }

  Future<void> enqueue(List<Book> books, ConversionOptions options) async {
    await _db.batch(
      (batch) => batch.insertAll(_db.conversions, [
        for (final book in books)
          ConversionsCompanion.insert(
            book: Value(book.id),
            title: book.title,
            format: book.format,
            status: ConversionStatus.queued,
            options: options.encode(),
            createdAt: DateTime.now(),
          ),
      ]),
    );
    await pump();
  }

  Future<void> retry(Conversion conversion) async {
    await _write(conversion.id, const ConversionsCompanion(status: Value(ConversionStatus.queued), error: Value(null)));
    await pump();
  }

  Future<void> cancel(Conversion conversion) async {
    if (state?.id == conversion.id) {
      _progress?.cancel();
    } else {
      await (_db.update(_db.conversions)..where((c) => c.id.equals(conversion.id) & c.status.equalsValue(ConversionStatus.queued))).write(
        const ConversionsCompanion(status: Value(ConversionStatus.cancelled)),
      );
    }
  }

  Future<void> remove(Conversion conversion) async {
    final path = conversion.outputPath;
    await (_db.delete(_db.conversions)..where((c) => c.id.equals(conversion.id))).go();
    if (path == null) return;
    final file = ref.read(libraryFilesProvider).resolve(path);
    if (await file.exists()) await file.delete();
  }

  File? output(Conversion conversion) => conversion.outputPath == null ? null : ref.read(libraryFilesProvider).resolve(conversion.outputPath!);

  Future<void> _write(int id, ConversionsCompanion change) => (_db.update(_db.conversions)..where((c) => c.id.equals(id))).write(change);

  /// Works through the queue until it is empty.
  Future<void> pump() async {
    if (_pumping) return;
    _pumping = true;
    try {
      while (ref.mounted) {
        final next =
            await (_db.select(_db.conversions)
                  ..where((c) => c.status.equalsValue(ConversionStatus.queued))
                  ..orderBy([(c) => OrderingTerm(expression: c.id)])
                  ..limit(1))
                .getSingleOrNull();
        if (next == null) break;
        await _run(next);
      }
    } finally {
      _pumping = false;
      if (ref.mounted) state = null;
    }
  }

  Future<void> _run(Conversion job) async {
    final files = ref.read(libraryFilesProvider);
    final library = ref.read(libraryProvider);
    final progress = _progress = EngineProgress();
    state = ActiveConversion(job.id, 0, 0);
    await _write(job.id, const ConversionsCompanion(status: Value(ConversionStatus.running)));
    final ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (ref.mounted) state = ActiveConversion(job.id, progress.done, progress.total);
    });
    final part = File(p.join(files.converted.path, '${job.id}.pdf.part'));
    final output = File(p.join(files.converted.path, '${job.id}.pdf'));
    try {
      final book = job.book == null ? null : await library.book(job.book!);
      if (book == null) throw const Failure('This book is no longer in your library.');
      final options = ConversionOptions.decode(job.options);
      final format = BookFormat.byName(book.format)!;
      final request = (
        input: library.readable(book).path,
        kind: format.engineKind,
        output: part.path,
        title: book.title,
        author: book.author ?? '',
        layout: options.layout,
        fonts: files.fonts.path,
        progress: progress.address,
      );
      final pages = await _onOwnIsolate(request);
      await part.rename(output.path);
      String? savedTo, problem;
      if (options.folder case final folder?) {
        try {
          await ref.read(platformFilesProvider).saveToFolder(output, pdfName(book.title), folder);
          savedTo = folder.name;
        } catch (_) {
          problem = 'Kept in Rubrium, but it could not be saved to ${folder.name}. Use “Save a copy” instead.';
        }
      }
      await _write(
        job.id,
        ConversionsCompanion(
          status: const Value(ConversionStatus.done),
          outputPath: Value(files.relative(output.path)),
          pages: Value(pages),
          sizeBytes: Value(await output.length()),
          savedTo: Value(savedTo),
          error: Value(problem),
          finishedAt: Value(DateTime.now()),
        ),
      );
    } catch (error) {
      if (await part.exists()) await part.delete();
      final cancelled = error is EngineException && error.failure == EngineFailure.cancelled;
      await _write(
        job.id,
        ConversionsCompanion(
          status: Value(cancelled ? ConversionStatus.cancelled : ConversionStatus.failed),
          error: Value(cancelled ? null : Failure.from(error).message),
          finishedAt: Value(DateTime.now()),
        ),
      );
    } finally {
      ticker.cancel();
      _progress = null;
      progress.dispose();
    }
  }
}

/// Kept out of the class so that the closure carries only the request.
Future<int> _onOwnIsolate(ConversionRequest request) => Isolate.run(() => convertFile(request), debugName: 'rubrium-convert');

typedef ConversionRequest = ({String input, String kind, String output, String title, String author, PageLayout layout, String fonts, int progress});

/// Writes the PDF, then opens the result to prove that it is complete.
/// Returns its page count.
int convertFile(ConversionRequest r) {
  setEngineFontDirectory(r.fonts);
  final source = EngineDocument.open(r.input, r.kind);
  try {
    if (source.isReflowable) source.layout(r.layout);
    source.convertToPdf(r.output, title: r.title, author: r.author, progress: EngineProgress.fromAddress(r.progress));
  } finally {
    source.close();
  }
  final result = EngineDocument.open(r.output, 'pdf');
  try {
    final pages = result.pageCount(0);
    if (pages == 0) throw const EngineException(EngineFailure.empty);
    return pages;
  } finally {
    result.close();
  }
}

String pdfName(String title) {
  final name = title.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim().replaceFirst(RegExp(r'^\.+'), '');
  final short = name.runes.length > 100 ? String.fromCharCodes(name.runes.take(100)).trim() : name;
  return '${short.isEmpty ? 'Untitled' : short}.pdf';
}

final conversionQueueProvider = NotifierProvider<ConversionQueue, ActiveConversion?>(ConversionQueue.new);
final conversionsProvider = StreamProvider<List<Conversion>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.conversions)..orderBy([(c) => OrderingTerm(expression: c.id, mode: OrderingMode.desc)])).watch();
});
