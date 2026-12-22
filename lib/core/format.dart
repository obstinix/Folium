/// Every document type Folium recognises, and how the engine should open it.
enum BookFormat {
  pdf('PDF', ['pdf'], engineKind: 'pdf'),
  epub('EPUB', ['epub'], engineKind: 'epub'),
  mobi('MOBI', ['mobi', 'prc'], engineKind: 'epub', copy: ReadingCopy.kindle),
  azw('AZW', ['azw'], engineKind: 'epub', copy: ReadingCopy.kindle),
  azw3('AZW3', ['azw3'], engineKind: 'epub', copy: ReadingCopy.kindle),
  djvu('DjVu', ['djvu', 'djv'], engineKind: 'djvu'),
  fb2('FB2', ['fb2'], engineKind: 'fb2'),
  cbz('CBZ', ['cbz'], engineKind: 'cbz', isComic: true),
  cbr('CBR', ['cbr'], engineKind: 'cbz', copy: ReadingCopy.comicArchive, isComic: true),
  xps('XPS', ['xps'], engineKind: 'xps'),
  oxps('OXPS', ['oxps'], engineKind: 'oxps'),
  ps('PostScript', ['ps', 'eps'], engineKind: 'pdf', copy: ReadingCopy.postScript),
  rtf('RTF', ['rtf'], engineKind: 'html', copy: ReadingCopy.richText);

  const BookFormat(this.label, this.extensions, {required this.engineKind, this.copy, this.isComic = false});

  final String label;
  final List<String> extensions;

  /// Name of the engine handler that opens the document or its reading copy.
  final String engineKind;

  /// Set when the original must be rebuilt into something the engine can page through.
  final ReadingCopy? copy;
  final bool isComic;

  /// PostScript is recognised so that it can be refused with a clear reason.
  bool get isSupported => this != ps;
  bool get convertsToPdf => this != pdf && isSupported;

  static BookFormat? fromExtension(String extension) {
    final wanted = extension.toLowerCase().replaceFirst('.', '');
    for (final format in values) {
      if (format.extensions.contains(wanted)) return format;
    }
    return null;
  }

  static BookFormat? byName(String name) => values.where((f) => f.name == name).firstOrNull;
}

enum ReadingCopy {
  kindle('epub'),
  comicArchive('cbz'),
  richText('html'),
  postScript('pdf');

  const ReadingCopy(this.extension);
  final String extension;
}
