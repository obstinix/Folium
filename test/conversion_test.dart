import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rubrium/convert/conversion_service.dart';
import 'package:rubrium/core/format.dart';
import 'package:rubrium/files/platform.dart';
import 'package:rubrium/library/library_repository.dart';
import 'package:rubrium/storage/database.dart';
import 'package:rubrium_engine/rubrium_engine.dart';

import 'support/harness.dart';

void main() {
  late TestLibrary library;
  late ConversionQueue queue;
  setUp(() async {
    library = TestLibrary();
    await library.open();
    queue = library.container.read(conversionQueueProvider.notifier);
  });
  tearDown(() => library.destroy());

  Future<List<Conversion>> rows() => library.db.select(library.db.conversions).get();

  test('converts a batch of different formats and records each result', () async {
    final books = [
      for (final name in ['sample.fb2', 'sample.cbz', 'sample.rtf', 'sample.xps', 'sample.ps', 'alice.azw3']) await library.bring(name),
    ];
    await queue.enqueue(books, const ConversionOptions(paper: PaperSize.a5));
    final done = await rows();
    expect([for (final r in done) (r.status, r.error)], everyElement((ConversionStatus.done, null)));
    for (final row in done) {
      final pdf = queue.output(row)!;
      expect(pdf.lengthSync(), row.sizeBytes);
      final doc = EngineDocument.open(pdf.path, 'pdf');
      expect(doc.pageCount(0), row.pages);
      expect(doc.metadata()['title'], row.title);
      if (BookFormat.byName(row.format)!.engineKind == 'epub') expect(doc.pageSize(0, 0), (420.0, 595.0));
      doc.close();
    }
    expect(library.files.converted.listSync().where((f) => f.path.endsWith('.part')), isEmpty);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('fixed pages keep their own size', () async {
    final book = await library.bring('sample.xps');
    await queue.enqueue([book], const ConversionOptions(paper: PaperSize.a5));
    final before = EngineDocument.open(library.container.read(libraryProvider).readable(book).path, 'xps');
    final after = EngineDocument.open(queue.output((await rows()).single)!.path, 'pdf');
    for (var i = 0; i < before.pageCount(0); i++) {
      final (w, h) = before.pageSize(0, i);
      final (w2, h2) = after.pageSize(0, i);
      expect(w2, closeTo(w, 1));
      expect(h2, closeTo(h, 1));
    }
    before.close();
    after.close();
  });

  test('a cancelled conversion leaves no file and can be repeated', () async {
    final book = await library.bring('moby.epub');
    final running = queue.enqueue([book], const ConversionOptions(paper: PaperSize.a5));
    final started = Completer<void>();
    final sub = library.container.listen(conversionQueueProvider, (_, active) {
      if ((active?.done ?? 0) > 0 && !started.isCompleted) started.complete();
    });
    await started.future;
    await queue.cancel((await rows()).single);
    await running;
    sub.close();
    expect((await rows()).single.status, ConversionStatus.cancelled);
    expect(library.files.converted.listSync(), isEmpty);

    await queue.retry((await rows()).single);
    expect((await rows()).single.status, ConversionStatus.done);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('a conversion stopped with the app is reported, cleaned up and can resume', () async {
    final book = await library.bring('sample.fb2');
    await library.db
        .into(library.db.conversions)
        .insert(
          ConversionsCompanion.insert(
            title: book.title,
            format: book.format,
            status: ConversionStatus.running,
            options: const ConversionOptions().encode(),
            createdAt: DateTime(2026),
          ),
        );
    final part = File('${library.files.converted.path}/1.pdf.part')..writeAsStringSync('half a file');
    await library.restart();
    queue = library.container.read(conversionQueueProvider.notifier);
    await queue.recover();
    expect((await rows()).single.status, ConversionStatus.interrupted);
    expect(part.existsSync(), isFalse);
  });

  test('explains a book that has gone missing', () async {
    final book = await library.bring('sample.fb2');
    library.files.resolve(book.filePath).deleteSync();
    await queue.enqueue([book], const ConversionOptions());
    final row = (await rows()).single;
    expect(row.status, ConversionStatus.failed);
    expect(row.error, isNotEmpty);
    expect(library.files.converted.listSync(), isEmpty);
  });

  test('saves to the chosen folder, and keeps the PDF if that fails', () async {
    final book = await library.bring('sample.cbz');
    const options = ConversionOptions(folder: OutputFolder('content://tree', 'Documents'));
    await queue.enqueue([book], options);
    expect((await rows()).single.savedTo, 'Documents');
    expect(library.platform.saved, {'Sample.pdf': (await rows()).single.sizeBytes});

    library.platform.folderFails = true;
    await queue.enqueue([book], options);
    final second = (await rows()).last;
    expect((second.status, second.savedTo), (ConversionStatus.done, null));
    expect(second.error, contains('Documents'));
    expect(queue.output(second)!.existsSync(), isTrue);

    await queue.remove(second);
    expect(queue.output(second)!.existsSync(), isFalse);
  });

  test('options survive being stored', () {
    const options = ConversionOptions(paper: PaperSize.letter, print: PrintSize.large, folder: OutputFolder('u', 'n'));
    final back = ConversionOptions.decode(options.encode());
    expect((back.paper, back.print, back.folder!.uri, back.folder!.name), (PaperSize.letter, PrintSize.large, 'u', 'n'));
  });

  test('file names are safe everywhere', () {
    expect(pdfName('Moby Dick; Or, The Whale'), 'Moby Dick; Or, The Whale.pdf');
    expect(pdfName('What? A/B: "C"'), 'What A B C.pdf');
    expect(pdfName('...'), 'Untitled.pdf');
    expect(pdfName('x' * 300).length, 104);
  });
}
