import 'dart:convert';
import 'dart:typed_data';

/// The result of reading an RTF file: a self-contained HTML page.
class RtfDocument {
  const RtfDocument({required this.html, this.title, this.author});
  final String html;
  final String? title;
  final String? author;
}

/// Converts RTF to HTML, keeping character and paragraph formatting, colours,
/// tables, lists, page breaks and embedded PNG or JPEG pictures.
RtfDocument convertRtf(Uint8List bytes) => _RtfReader(bytes).read();

class _Style {
  bool bold = false, italic = false, underline = false, strike = false, hidden = false, smallCaps = false;
  int size = 24, color = 0, script = 0, font = 0;
  int unicodeSkip = 1;
  // Paragraph properties, which RTF also scopes to groups.
  String align = '';
  int left = 0, first = 0, before = 0, after = 0, outline = -1;
  bool inTable = false;

  _Style copy() => _Style()
    ..bold = bold
    ..italic = italic
    ..underline = underline
    ..strike = strike
    ..hidden = hidden
    ..smallCaps = smallCaps
    ..size = size
    ..color = color
    ..script = script
    ..font = font
    ..unicodeSkip = unicodeSkip
    ..align = align
    ..left = left
    ..first = first
    ..before = before
    ..after = after
    ..outline = outline
    ..inTable = inTable;

  void plain() {
    bold = italic = underline = strike = hidden = smallCaps = false;
    size = 24;
    color = script = 0;
  }

  void resetParagraph() {
    align = '';
    left = first = before = after = 0;
    outline = -1;
    inTable = false;
  }
}

enum _Target { body, skip, fonts, colors, title, author, picture }

class _Group {
  _Group(this.style, this.target);
  final _Style style;
  _Target target;
}

class _RtfReader {
  _RtfReader(this.data);

  final Uint8List data;
  int pos = 0;

  final body = StringBuffer();

  /// Set by a page break: the next paragraph or table starts a new page.
  bool newPage = false;
  final runs = StringBuffer();
  final title = StringBuffer(), author = StringBuffer();
  final colors = <String>[];
  final fontCharsets = <int, int>{};
  int red = 0, green = 0, blue = 0, fontBeingDefined = 0;
  bool colorSet = false;
  int codepage = 1252;
  int skipCharacters = 0;
  int? highSurrogate;

  final stack = <_Group>[];
  _Style style = _Style();
  _Target target = _Target.body;

  // Pictures
  StringBuffer pictureHex = StringBuffer();
  BytesBuilder pictureBinary = BytesBuilder();
  String? pictureType;
  int pictureWidth = 0, pictureHeight = 0;

  // Tables
  final row = <String>[];
  bool tableOpen = false;
  bool paragraphHasContent = false;

  RtfDocument read() {
    if (data.length < 6 || latin1.decode(data.sublist(0, 5)) != r'{\rtf') throw const FormatException('not an RTF file');
    while (pos < data.length) {
      final c = data[pos++];
      switch (c) {
        case 0x7B:
          stack.add(_Group(style, target));
          style = style.copy();
          skipCharacters = 0;
        case 0x7D:
          if (stack.isEmpty) break;
          final ended = target;
          final group = stack.removeLast();
          if (ended == _Target.picture && group.target != _Target.picture) _finishPicture(group.target);
          style = group.style;
          target = group.target;
          skipCharacters = 0;
        case 0x5C:
          _control();
        case 0x0D || 0x0A:
          break;
        default:
          _byte(c);
      }
    }
    _endParagraph(force: false);
    _closeTable();
    final text = title.toString().trim(), by = author.toString().trim();
    return RtfDocument(
      title: text.isEmpty ? null : text,
      author: by.isEmpty ? null : by,
      html:
          '<!DOCTYPE html><html><head><meta charset="utf-8"/><title>${_escape(text)}</title><style>'
          'table{border-collapse:collapse;margin:0.6em 0}td{border:1px solid #888;padding:0.25em 0.5em;vertical-align:top}'
          'p{margin:0 0 0.5em 0;text-indent:0}</style></head><body>$body</body></html>',
    );
  }

  void _control() {
    if (pos >= data.length) return;
    final c = data[pos++];
    if (!_isLetter(c)) {
      switch (c) {
        case 0x27:
          if (pos + 2 > data.length) return;
          final value = int.tryParse(latin1.decode(data.sublist(pos, pos + 2)), radix: 16);
          pos += 2;
          if (value != null) _byte(value);
        case 0x2A:
          target = _Target.skip; // Optional destination; a known name below re-enables it.
          _peekKnownDestination();
        case 0x7E:
          _text('\u00A0');
        case 0x5F:
          _text('\u2011');
        case 0x2D:
          _text('\u00AD');
        case 0x0A || 0x0D:
          _word('par', null);
        case 0x5C || 0x7B || 0x7D:
          _byte(c);
      }
      return;
    }
    final start = pos - 1;
    while (pos < data.length && _isLetter(data[pos])) {
      pos++;
    }
    final word = latin1.decode(data.sublist(start, pos));
    final numberStart = pos;
    if (pos < data.length && data[pos] == 0x2D) pos++;
    while (pos < data.length && data[pos] >= 0x30 && data[pos] <= 0x39) {
      pos++;
    }
    final number = pos > numberStart ? int.tryParse(latin1.decode(data.sublist(numberStart, pos))) : null;
    if (pos < data.length && data[pos] == 0x20) pos++;
    _word(word, number);
  }

  void _peekKnownDestination() {
    // Word wraps modern pictures as {\*\shppict{\pict ...}}.
    const wanted = r'\shppict';
    if (pos + wanted.length <= data.length && latin1.decode(data.sublist(pos, pos + wanted.length)) == wanted) {
      pos += wanted.length;
      target = stack.isEmpty ? _Target.body : stack.last.target;
    }
  }

  void _word(String word, int? n) {
    final on = n != 0;
    if (word == 'bin') {
      final end = (pos + (n ?? 0)).clamp(pos, data.length);
      if (target == _Target.picture) pictureBinary.add(data.sublist(pos, end));
      pos = end;
      return;
    }
    if (target == _Target.skip) return;
    switch (word) {
      // Destinations
      case 'fonttbl':
        target = _Target.fonts;
      case 'colortbl':
        target = _Target.colors;
      case 'title':
        target = _Target.title;
      case 'author':
        target = _Target.author;
      case 'pict':
        target = _Target.picture;
        pictureHex = StringBuffer();
        pictureBinary = BytesBuilder();
        pictureType = null;
        pictureWidth = pictureHeight = 0;
      case 'stylesheet' ||
          'listtable' ||
          'listoverridetable' ||
          'revtbl' ||
          'rsidtbl' ||
          'generator' ||
          'header' ||
          'headerl' ||
          'headerr' ||
          'headerf' ||
          'footer' ||
          'footerl' ||
          'footerr' ||
          'footerf' ||
          'footnote' ||
          'fldinst' ||
          'nonshppict' ||
          'themedata' ||
          'colorschememapping' ||
          'latentstyles' ||
          'datastore' ||
          'xmlnstbl' ||
          'subject' ||
          'keywords' ||
          'comment' ||
          'doccomm' ||
          'operator' ||
          'company' ||
          'manager' ||
          'category' ||
          'hlinkbase' ||
          'creatim' ||
          'revtim' ||
          'printim' ||
          'object' ||
          'bkmkstart' ||
          'bkmkend' ||
          'pntxtb' ||
          'pntxta':
        target = _Target.skip;
      // Encoding
      case 'ansicpg':
        codepage = n ?? 1252;
      case 'uc':
        style.unicodeSkip = n ?? 1;
      case 'u':
        _unicode(n ?? 0);
      case 'f':
        if (target == _Target.fonts) {
          fontBeingDefined = n ?? 0;
        } else {
          style.font = n ?? 0;
        }
      case 'fcharset':
        fontCharsets[fontBeingDefined] = n ?? 0;
      // Colours
      case 'red':
        red = n ?? 0;
        colorSet = true;
      case 'green':
        green = n ?? 0;
        colorSet = true;
      case 'blue':
        blue = n ?? 0;
        colorSet = true;
      // Character formatting
      case 'plain':
        style.plain();
      case 'b':
        style.bold = on;
      case 'i':
        style.italic = on;
      case 'ul' || 'ulw' || 'uld' || 'uldb':
        style.underline = on;
      case 'ulnone':
        style.underline = false;
      case 'strike' || 'striked':
        style.strike = on;
      case 'scaps':
        style.smallCaps = on;
      case 'v':
        style.hidden = on;
      case 'super':
        style.script = on ? 1 : 0;
      case 'sub':
        style.script = on ? -1 : 0;
      case 'nosupersub':
        style.script = 0;
      case 'fs':
        style.size = n ?? 24;
      case 'cf':
        style.color = n ?? 0;
      // Paragraphs
      case 'pard':
        style.resetParagraph();
      case 'qc':
        style.align = 'center';
      case 'qr':
        style.align = 'right';
      case 'qj':
        style.align = 'justify';
      case 'ql':
        style.align = 'left';
      case 'li':
        style.left = n ?? 0;
      case 'fi':
        style.first = n ?? 0;
      case 'sb':
        style.before = n ?? 0;
      case 'sa':
        style.after = n ?? 0;
      case 'outlinelevel':
        style.outline = n ?? -1;
      case 'intbl':
        style.inTable = true;
      case 'par' || 'sect':
        if (style.inTable) {
          _raw('<br/>');
        } else {
          _endParagraph(force: true);
        }
      case 'line':
        if (_visible) _raw('<br/>');
      case 'page':
        _endParagraph(force: false);
        _closeTable();
        newPage = true;
      // Tables
      case 'trowd':
        row.clear();
      case 'cell':
        _flush();
        row.add(runs.toString());
        runs.clear();
      case 'row':
        // The engine honours page breaks on blocks but not on tables.
        if (!tableOpen) body.write(_takeBreak() ? '<div style="page-break-before:always"><table>' : '<div><table>');
        tableOpen = true;
        body.write('<tr>${row.map((cell) => '<td>${cell.isEmpty ? '&#160;' : cell}</td>').join()}</tr>');
        row.clear();
      // Pictures
      case 'pngblip':
        pictureType = 'image/png';
      case 'jpegblip':
        pictureType = 'image/jpeg';
      case 'picwgoal':
        pictureWidth = n ?? 0;
      case 'pichgoal':
        pictureHeight = n ?? 0;
      // Symbols
      case 'tab':
        _text('\u2003');
      case 'emdash':
        _text('\u2014');
      case 'endash':
        _text('\u2013');
      case 'lquote':
        _text('\u2018');
      case 'rquote':
        _text('\u2019');
      case 'ldblquote':
        _text('\u201C');
      case 'rdblquote':
        _text('\u201D');
      case 'bullet':
        _text('\u2022');
      case 'emspace':
        _text('\u2003');
      case 'enspace':
        _text('\u2002');
    }
  }

  void _unicode(int value) {
    final code = value < 0 ? value + 65536 : value;
    if (code >= 0xD800 && code < 0xDC00) {
      highSurrogate = code;
    } else if (code >= 0xDC00 && code < 0xE000) {
      if (highSurrogate != null) _text(String.fromCharCodes([highSurrogate!, code]));
      highSurrogate = null;
    } else {
      _text(String.fromCharCode(code));
    }
    skipCharacters = style.unicodeSkip;
  }

  void _byte(int c) {
    if (skipCharacters > 0) {
      skipCharacters--;
      return;
    }
    switch (target) {
      case _Target.skip || _Target.fonts:
        return;
      case _Target.picture:
        if (_isHex(c)) pictureHex.writeCharCode(c);
      case _Target.colors:
        if (c == 0x3B) {
          colors.add(colorSet ? '#${[red, green, blue].map((v) => v.clamp(0, 255).toRadixString(16).padLeft(2, '0')).join()}' : '');
          red = green = blue = 0;
          colorSet = false;
        }
      default:
        _text(String.fromCharCode(c < 0x80 ? c : _decode(c)));
    }
  }

  int _decode(int c) {
    final page = switch (fontCharsets[style.font]) {
      204 => 1251,
      238 => 1250,
      _ => codepage,
    };
    if (page == 1251) {
      if (c >= 0xC0) return c - 0xC0 + 0x410;
      if (c == 0xA8) return 0x401;
      if (c == 0xB8) return 0x451;
      if (c == 0xB9) return 0x2116;
    }
    if (page == 1250 && c >= 0x8A) return _cp1250[c] ?? c;
    if (c < 0xA0) return _cp1252[c - 0x80];
    return c;
  }

  bool get _visible => target == _Target.body && !style.hidden;

  void _text(String text) {
    switch (target) {
      case _Target.title:
        title.write(text);
      case _Target.author:
        author.write(text);
      case _Target.body:
        if (style.hidden) return;
        if (tableOpen && !style.inTable) _closeTable();
        _appendRun(text);
      default:
        return;
    }
  }

  String _spanCss = '';
  final _span = StringBuffer();

  void _appendRun(String text) {
    final css = [
      if (style.bold) 'font-weight:bold',
      if (style.italic) 'font-style:italic',
      if (style.underline) 'text-decoration:underline',
      if (style.strike) 'text-decoration:line-through',
      if (style.smallCaps) 'font-variant:small-caps',
      if (style.script != 0) 'vertical-align:${style.script > 0 ? 'super' : 'sub'};font-size:0.75em',
      if (style.script == 0 && style.size != 24) 'font-size:${(style.size / 24).toStringAsFixed(2)}em',
      if (style.color > 0 && style.color < colors.length && colors[style.color].isNotEmpty) 'color:${colors[style.color]}',
    ].join(';');
    // Consecutive characters in one style share a span.
    if (css != _spanCss) _flush();
    _spanCss = css;
    _span.write(_escape(text));
  }

  void _flush() {
    if (_span.isEmpty) return;
    runs.write(_spanCss.isEmpty ? '$_span' : '<span style="$_spanCss">$_span</span>');
    _span.clear();
  }

  void _raw(String html) {
    _flush();
    runs.write(html);
  }

  void _endParagraph({required bool force}) {
    _flush();
    if (runs.isEmpty && !force) return;
    if (!style.inTable) _closeTable();
    final css = [
      if (_takeBreak()) 'page-break-before:always',
      if (style.align.isNotEmpty) 'text-align:${style.align}',
      if (style.left > 0) 'margin-left:${_em(style.left)}',
      if (style.first != 0) 'text-indent:${_em(style.first)}',
      if (style.before > 0) 'margin-top:${_em(style.before)}',
      if (style.after > 0) 'margin-bottom:${_em(style.after)}',
    ].join(';');
    final tag = style.outline >= 0 && style.outline < 6 ? 'h${style.outline + 1}' : 'p';
    body.write('<$tag${css.isEmpty ? '' : ' style="$css"'}>${runs.isEmpty ? '&#160;' : runs}</$tag>');
    runs.clear();
  }

  bool _takeBreak() {
    final wanted = newPage;
    newPage = false;
    return wanted;
  }

  void _closeTable() {
    if (tableOpen) body.write('</table></div>');
    tableOpen = false;
  }

  void _finishPicture(_Target outer) {
    if (outer != _Target.body || pictureType == null) return;
    var bytes = pictureBinary.takeBytes();
    if (bytes.isEmpty) {
      final hex = pictureHex.toString();
      bytes = Uint8List(hex.length ~/ 2);
      for (var i = 0; i < bytes.length; i++) {
        bytes[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
      }
    }
    if (bytes.isEmpty) return;
    final size = pictureWidth > 0 && pictureHeight > 0 ? ' width="${pictureWidth ~/ 20}" height="${pictureHeight ~/ 20}"' : '';
    _raw('<img$size src="data:$pictureType;base64,${base64Encode(bytes)}"/>');
  }

  static String _em(int twips) => '${(twips / 240).toStringAsFixed(2)}em';
  static bool _isLetter(int c) => (c >= 0x61 && c <= 0x7A) || (c >= 0x41 && c <= 0x5A);
  static bool _isHex(int c) => (c >= 0x30 && c <= 0x39) || (c >= 0x61 && c <= 0x66) || (c >= 0x41 && c <= 0x46);
  static String _escape(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

  static const _cp1252 = [
    0x20AC,
    0x81,
    0x201A,
    0x192,
    0x201E,
    0x2026,
    0x2020,
    0x2021,
    0x2C6,
    0x2030,
    0x160,
    0x2039,
    0x152,
    0x8D,
    0x17D,
    0x8F,
    0x90,
    0x2018,
    0x2019,
    0x201C,
    0x201D,
    0x2022,
    0x2013,
    0x2014,
    0x2DC,
    0x2122,
    0x161,
    0x203A,
    0x153,
    0x9D,
    0x17E,
    0x178,
  ];
  static const _cp1250 = {
    0x8A: 0x160,
    0x8C: 0x15A,
    0x8D: 0x164,
    0x8E: 0x17D,
    0x8F: 0x179,
    0x91: 0x2018,
    0x92: 0x2019,
    0x93: 0x201C,
    0x94: 0x201D,
    0x95: 0x2022,
    0x96: 0x2013,
    0x97: 0x2014,
    0x9A: 0x161,
    0x9C: 0x15B,
    0x9D: 0x165,
    0x9E: 0x17E,
    0x9F: 0x17A,
    0xA3: 0x141,
    0xA5: 0x104,
    0xAA: 0x15E,
    0xAF: 0x17B,
    0xB3: 0x142,
    0xB9: 0x105,
    0xBA: 0x15F,
    0xBC: 0x13D,
    0xBE: 0x13E,
    0xBF: 0x17C,
    0xC0: 0x154,
    0xC3: 0x102,
    0xC5: 0x139,
    0xC6: 0x106,
    0xC8: 0x10C,
    0xCA: 0x118,
    0xCC: 0x11A,
    0xCF: 0x10E,
    0xD0: 0x110,
    0xD1: 0x143,
    0xD2: 0x147,
    0xD5: 0x150,
    0xD8: 0x158,
    0xD9: 0x16E,
    0xDB: 0x170,
    0xDE: 0x162,
    0xE0: 0x155,
    0xE3: 0x103,
    0xE5: 0x13A,
    0xE6: 0x107,
    0xE8: 0x10D,
    0xEA: 0x119,
    0xEC: 0x11B,
    0xEF: 0x10F,
    0xF0: 0x111,
    0xF1: 0x144,
    0xF2: 0x148,
    0xF5: 0x151,
    0xF8: 0x159,
    0xF9: 0x16F,
    0xFB: 0x171,
    0xFE: 0x163,
  };
}
