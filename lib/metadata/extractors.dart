import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:xml/xml.dart';

import '../core/format.dart';
import 'book_metadata.dart';

/// More than any real book needs. Beyond this, details are left out rather than
/// filling the memory: a small archive can hold an endless page of blanks.
const _xmlLimit = 8 << 20, _coverLimit = 64 << 20, _fb2Limit = 48 << 20;

/// Reads metadata straight from the container. Runs offline and never throws:
/// a book with broken metadata is still a book.
BookMetadata readContainerMetadata(BookFormat format, String path) {
  try {
    return switch (format.engineKind) {
      'epub' => _epub(path),
      'fb2' => _fb2(path),
      'cbz' => _comic(path),
      'xps' || 'oxps' => _xps(path),
      _ => const BookMetadata(),
    };
  } catch (_) {
    return const BookMetadata();
  }
}

T _withZip<T>(String path, T Function(Archive zip) read) {
  final input = InputFileStream(path);
  try {
    return read(ZipDecoder().decodeStream(input));
  } finally {
    input.closeSync();
  }
}

ArchiveFile? _entry(Archive zip, String name) {
  final wanted = name.toLowerCase();
  return zip.files.where((f) => f.isFile && f.name.toLowerCase() == wanted).firstOrNull;
}

/// The entry's contents. It never unpacks to more than the size it declares.
Uint8List? _read(ArchiveFile? entry, int limit) => entry == null || entry.size > limit ? null : entry.readBytes();

XmlDocument? _xml(Archive zip, String name) {
  final bytes = _read(_entry(zip, name), _xmlLimit);
  return bytes == null ? null : XmlDocument.parse(_decode(bytes));
}

String _decode(Uint8List bytes) {
  if (bytes.length > 2 && bytes[0] == 0xFF && bytes[1] == 0xFE) return _utf16(bytes, Endian.little);
  if (bytes.length > 2 && bytes[0] == 0xFE && bytes[1] == 0xFF) return _utf16(bytes, Endian.big);
  final start = bytes.length > 3 && bytes[0] == 0xEF && bytes[1] == 0xBB ? 3 : 0;
  final head = latin1.decode(bytes.sublist(0, bytes.length.clamp(0, 200))).toLowerCase();
  if (head.contains('windows-1251')) return String.fromCharCodes(bytes.map(_cp1251));
  if (head.contains('iso-8859-1') || head.contains('windows-1252')) return latin1.decode(bytes);
  return utf8.decode(start == 0 ? bytes : Uint8List.sublistView(bytes, start), allowMalformed: true);
}

String _utf16(Uint8List bytes, Endian endian) {
  final data = ByteData.sublistView(bytes, 2);
  return String.fromCharCodes([for (var i = 0; i + 1 < data.lengthInBytes; i += 2) data.getUint16(i, endian)]);
}

int _cp1251(int b) {
  if (b < 0x80) return b;
  if (b >= 0xC0) return b - 0xC0 + 0x410;
  return const {0xA8: 0x401, 0xB8: 0x451, 0xAB: 0xAB, 0xBB: 0xBB, 0x96: 0x2013, 0x97: 0x2014, 0x93: 0x201C, 0x94: 0x201D, 0x85: 0x2026, 0xB9: 0x2116, 0xA0: 0xA0}[b] ?? 0x20;
}

String? _first(XmlNode root, String name) => cleanText(root.descendantElements.where((e) => e.localName == name).firstOrNull?.innerText);

String? _year(String? date) => date == null ? null : RegExp(r'\d{4}').firstMatch(date)?.group(0) ?? cleanText(date);

// --- EPUB (and Kindle reading copies) ------------------------------------------

BookMetadata _epub(String path) => _withZip(path, (zip) {
      final container = _xml(zip, 'META-INF/container.xml');
      final opfPath = container?.descendantElements.where((e) => e.localName == 'rootfile').firstOrNull?.getAttribute('full-path');
      final opf = opfPath == null ? null : _xml(zip, opfPath);
      if (opf == null) return const BookMetadata();
      final base = opfPath!.contains('/') ? opfPath.substring(0, opfPath.lastIndexOf('/') + 1) : '';
      final metadata = opf.descendantElements.where((e) => e.localName == 'metadata').firstOrNull ?? opf.rootElement;

      final creators = metadata.descendantElements
          .where((e) => e.localName == 'creator')
          .where((e) => const {null, 'aut'}.contains(e.attributes.where((a) => a.localName == 'role').firstOrNull?.value))
          .map((e) => cleanText(e.innerText))
          .nonNulls;
      String? isbn;
      for (final id in metadata.descendantElements.where((e) => const {'identifier', 'source'}.contains(e.localName))) {
        isbn ??= findIsbn(id.innerText);
      }
      return BookMetadata(
        title: _first(metadata, 'title'),
        author: creators.isEmpty ? null : creators.toSet().join(', '),
        publisher: _first(metadata, 'publisher'),
        published: _year(_first(metadata, 'date')),
        language: _first(metadata, 'language'),
        isbn: isbn,
        description: _first(metadata, 'description'),
        cover: _epubCover(zip, opf, base),
      );
    });

Uint8List? _epubCover(Archive zip, XmlDocument opf, String base) {
  final items = opf.descendantElements.where((e) => e.localName == 'item').toList();
  bool isImage(XmlElement e) => (e.getAttribute('media-type') ?? '').startsWith('image/') && e.getAttribute('media-type') != 'image/svg+xml';
  Uint8List? load(XmlElement? item) {
    final href = item?.getAttribute('href');
    if (href == null) return null;
    return _read(_entry(zip, Uri.parse(base).resolve(href).path) ?? _entry(zip, Uri.decodeFull(base + href)), _coverLimit);
  }

  final declared = items.where((e) => (e.getAttribute('properties') ?? '').split(' ').contains('cover-image')).firstOrNull;
  if (declared != null && isImage(declared)) return load(declared);
  final id = opf.descendantElements.where((e) => e.localName == 'meta' && e.getAttribute('name') == 'cover').firstOrNull?.getAttribute('content');
  final named = items.where((e) => isImage(e) && e.getAttribute('id') == id).firstOrNull;
  if (named != null) return load(named);
  return load(items.where((e) => isImage(e) && '${e.getAttribute('id')} ${e.getAttribute('href')}'.toLowerCase().contains('cover')).firstOrNull);
}

// --- FB2 ------------------------------------------------------------------------

BookMetadata _fb2(String path) {
  if (File(path).lengthSync() > _fb2Limit) return const BookMetadata();
  final doc = XmlDocument.parse(_decode(File(path).readAsBytesSync()));
  XmlElement? find(XmlNode? root, String name) => root?.descendantElements.where((e) => e.localName == name).firstOrNull;
  final title = find(doc, 'title-info');
  final publish = find(doc, 'publish-info');
  final authors = <String>[];
  for (final a in title?.childElements.where((e) => e.localName == 'author') ?? <XmlElement>[]) {
    final parts = [for (final n in ['first-name', 'middle-name', 'last-name']) _first(a, n)].nonNulls.join(' ');
    final name = parts.isEmpty ? _first(a, 'nickname') : parts;
    if (name != null) authors.add(name);
  }
  Uint8List? cover;
  final image = find(find(title, 'coverpage'), 'image');
  final href = image?.attributes.where((a) => a.localName == 'href').firstOrNull?.value.replaceFirst('#', '');
  if (href != null) {
    final binary = doc.descendantElements.where((e) => e.localName == 'binary' && e.getAttribute('id') == href).firstOrNull;
    if (binary != null) cover = base64Decode(binary.innerText.replaceAll(RegExp(r'\s'), ''));
  }
  String? of(XmlElement? e, String n) => e == null ? null : _first(e, n);
  return BookMetadata(
    title: of(title, 'book-title'),
    author: authors.isEmpty ? null : authors.join(', '),
    publisher: of(publish, 'publisher'),
    published: of(publish, 'year') ?? _year(of(title, 'date')),
    language: of(title, 'lang'),
    isbn: findIsbn(of(publish, 'isbn')),
    description: of(title, 'annotation'),
    cover: cover,
  );
}

// --- Comics ---------------------------------------------------------------------

BookMetadata _comic(String path) => _withZip(path, (zip) {
      final entry = zip.files.where((f) => f.name.toLowerCase().endsWith('comicinfo.xml')).firstOrNull;
      if (entry == null) return const BookMetadata();
      final info = XmlDocument.parse(_decode(_read(entry, _xmlLimit)!));
      final series = _first(info, 'Series'), number = _first(info, 'Number'), title = _first(info, 'Title');
      final numbered = series == null ? null : (number == null ? series : '$series #$number');
      return BookMetadata(
        title: numbered == null ? title : (title == null ? numbered : '$numbered: $title'),
        author: _first(info, 'Writer') ?? _first(info, 'Penciller'),
        publisher: _first(info, 'Publisher'),
        published: _first(info, 'Year'),
        language: _first(info, 'LanguageISO'),
        description: _first(info, 'Summary'),
      );
    });

// --- XPS ------------------------------------------------------------------------

BookMetadata _xps(String path) => _withZip(path, (zip) {
      final core = zip.files.where((f) => f.name.toLowerCase().endsWith('.psmdcp') || f.name.toLowerCase() == 'docprops/core.xml').firstOrNull;
      if (core == null) return const BookMetadata();
      final info = XmlDocument.parse(_decode(_read(core, _xmlLimit)!));
      return BookMetadata(title: _first(info, 'title'), author: _first(info, 'creator'), published: _year(_first(info, 'created')), language: _first(info, 'language'), description: _first(info, 'description'));
    });
