import 'dart:typed_data';

/// What could be learned about a book from the file itself.
class BookMetadata {
  const BookMetadata({this.title, this.author, this.publisher, this.published, this.language, this.isbn, this.description, this.cover});

  final String? title;
  final String? author;
  final String? publisher;
  final String? published;
  final String? language;
  final String? isbn;
  final String? description;

  /// Encoded image bytes, exactly as stored in the book.
  final Uint8List? cover;

  /// Fills gaps in this metadata from [other].
  BookMetadata or(BookMetadata other) => BookMetadata(
    title: title ?? other.title,
    author: author ?? other.author,
    publisher: publisher ?? other.publisher,
    published: published ?? other.published,
    language: language ?? other.language,
    isbn: isbn ?? other.isbn,
    description: description ?? other.description,
    cover: cover ?? other.cover,
  );
}

String? cleanText(String? value) {
  if (value == null) return null;
  final text = value.replaceAll(RegExp(r'<[^>]*>'), ' ').replaceAll('\u0000', '').replaceAll(RegExp(r'\s+'), ' ').trim();
  return text.isEmpty ||
          text.toLowerCase() == 'unknown' ||
          text.toLowerCase() == 'untitled' ||
          text == 'anonymous' ||
          text == '(anonymous)' ||
          text == '(unspecified)'
      ? null
      : text;
}

/// Finds a valid ISBN-10 or ISBN-13 in free text.
String? findIsbn(String? value) {
  if (value == null) return null;
  for (final match in RegExp(r'(?:97[89][-\s]?)?(?:\d[-\s]?){9}[\dXx]').allMatches(value)) {
    final digits = match.group(0)!.replaceAll(RegExp(r'[-\s]'), '').toUpperCase();
    if (_validIsbn(digits)) return digits;
  }
  return null;
}

bool _validIsbn(String d) {
  if (d.length == 13) {
    if (d.contains('X')) return false;
    var sum = 0;
    for (var i = 0; i < 13; i++) {
      sum += int.parse(d[i]) * (i.isEven ? 1 : 3);
    }
    return sum % 10 == 0;
  }
  if (d.length == 10) {
    var sum = 0;
    for (var i = 0; i < 10; i++) {
      if (d[i] == 'X' && i != 9) return false;
      sum += (d[i] == 'X' ? 10 : int.parse(d[i])) * (10 - i);
    }
    return sum % 11 == 0;
  }
  return false;
}

/// Turns "the_great-book (1).epub" into "The great book".
String titleFromFileName(String name) {
  var base = name.replaceFirst(RegExp(r'\.[A-Za-z0-9]{2,5}$'), '');
  base = base.replaceAll('_', ' ').replaceAll(RegExp(r'\s*\(\d+\)$'), '');
  if (!base.contains(' ')) base = base.replaceAll('-', ' ');
  base = base.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (base.isEmpty) return 'Untitled';
  return base[0].toUpperCase() + base.substring(1);
}

/// Sort key that ignores leading articles.
String sortKey(String title) => title.toLowerCase().replaceFirst(RegExp(r'^(the|a|an)\s+'), '').trim();
