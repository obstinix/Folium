import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Rubrium's own icons: 24-unit grid, square joins, one stroke weight. Drawn
/// from path data so that they stay sharp and share the ribbon and page motifs.
enum RubriumIcon {
  library('M4 20V5h4v15 M8 20V8h4v12 M13.2 7.2l3.8-1 3.6 13.4-3.8 1z M3 20h12'),
  pages('M6 3h8l4 4v14H6z M14 3v4h4 M12 11v6 M9.5 14.5 12 17l2.5-2.5'),
  journal('M12 6.5C10 5 7 4.500 3.500 4.500V18c3.500 0 6.500.5 8.500 2 2-1.500 5-2 8.500-2V4.500C17 4.500 14 5 12 6.500z M12 6.500V20'),
  search('M10.500 4a6.500 6.500 0 1 0 0 13 6.500 6.500 0 1 0 0-13z M15.300 15.300 20.500 20.500'),
  add('M12 4.500v15 M4.500 12h15'),
  back('M20 12H4.500 M10.500 5.500 4 12l6.500 6.500'),
  close('M5.500 5.500l13 13 M18.500 5.500l-13 13'),
  more('M12 5v.01 M12 12v.01 M12 19v.01', dots: true),
  view('M4 7h9 M17 7h3 M15 4.500v5 M4 17h3 M11 17h9 M9 14.500v5'),
  settings('M12 3l7.800 4.500v9L12 21l-7.800-4.500v-9z M12 8.700a3.300 3.300 0 1 0 0 6.600 3.300 3.300 0 1 0 0-6.600z'),
  grid('M4.500 4.500h6v8h-6z M13.500 4.500h6v8h-6z M4.500 16h6 M13.500 16h6 M4.500 19.500h4 M13.500 19.500h4'),
  list('M4.500 4.500h3v5h-3z M4.500 14.500h3v5h-3z M11 5.500h8.500 M11 8.500h5 M11 15.500h8.500 M11 18.500h5'),
  star('M12 3.800l2.500 5.300 5.700.8-4.100 4.100 1 5.800-5.100-2.800-5.100 2.800 1-5.800L3.800 9.900l5.700-.8z'),
  ribbon('M7 3.500h10V20.500l-5-4-5 4z'),
  contents('M4 6h13 M8 12h12 M8 18h9 M4 12h1.700 M4 18h1.700'),
  speaker('M4 9.500v5h3.500L12 18.500v-13L7.500 9.500z M15.500 9a4 4 0 0 1 0 6 M18 6.500a7.500 7.500 0 0 1 0 11'),
  play('M7.500 4.500 19 12 7.500 19.500z'),
  pause('M8 5v14 M16 5v14'),
  next('M5 5l9 7-9 7z M18.500 5v14'),
  previous('M19 5l-9 7 9 7z M5.500 5v14'),
  note('M4.500 4.500h15v10.500l-4.500 4.500H4.500z M19.500 15H15v4.500 M8 9h8 M8 12.500h4'),
  marker('M8.500 15.500 5 19v1h5l2-2 M8.500 15.500l3.500 3 8-9.500-4-4z'),
  copy('M8.500 8.500h11v11h-11z M15.500 8.500v-4h-11v11h4'),
  share('M12 15V3.800 M7.800 8 12 3.800 16.200 8 M6 11.500H4.800v8.700h14.400v-8.700H18'),
  dictionary('M5 5.500A2 2 0 0 1 7 3.500h12v17H7a2 2 0 0 1-2-2z M5 18.500a2 2 0 0 1 2-2h12 M9.300 13l2.700-6.500 2.700 6.500 M10.200 11h3.600'),
  trash('M4.500 6.500h15 M9 6.500v-3h6v3 M6.500 6.500l1 14h9l1-14 M10.300 10.500v6 M13.700 10.500v6'),
  edit('M4.500 19.500l1-4.500L16 4.500l3.500 3.500L9 18.500z M13.500 7l3.500 3.500'),
  check('M4.500 12.500l5 5 10-11'),
  forward('M9 5l7 7-7 7'),
  folder('M3.500 5.500h6l2 2.500h9v11h-17z'),
  lock('M5.500 10.500h13v9.500h-13z M8.500 10.500V7.500a3.500 3.500 0 0 1 7 0v3'),
  save('M12 4v11.500 M7.500 11l4.500 4.500 4.500-4.500 M4.500 20h15'),
  retry('M19.500 12a7.500 7.500 0 1 1-2.300-5.400 M19.500 3.500v4.500H15'),
  sun('M12 8a4 4 0 1 0 0 8 4 4 0 1 0 0-8z M12 2.500v2 M12 19.500v2 M2.500 12h2 M19.500 12h2 M5.300 5.300l1.400 1.400 M17.300 17.300l1.400 1.400 M18.700 5.300l-1.400 1.400 M6.700 17.300l-1.400 1.400'),
  info('M12 3.500a8.500 8.500 0 1 0 0 17 8.500 8.500 0 1 0 0-17z M12 11v5.500 M12 7v1.700'),
  shelf('M3.500 19.500h17 M6 19.500v-9h3.500v9 M9.500 19.500v-13H13v13 M16.500 19.500v-7H13');

  const RubriumIcon(this.data, {this.dots = false});
  final String data;
  final bool dots;

  static final _cache = <RubriumIcon, Path>{};
  Path get path => _cache[this] ??= parseSvgPath(data);
}

class Glyph extends StatelessWidget {
  const Glyph(this.icon, {super.key, this.size, this.color, this.filled = false});

  final RubriumIcon icon;
  final double? size;
  final Color? color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final side = size ?? theme.size ?? 24;
    return SizedBox.square(
      dimension: side,
      child: CustomPaint(painter: _GlyphPainter(icon, color ?? theme.color ?? const Color(0xFF000000), filled)),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.icon, this.color, this.filled);
  final RubriumIcon icon;
  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = icon.dots ? 2.6 : 1.7
      ..strokeCap = icon.dots ? StrokeCap.round : StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;
    if (filled) canvas.drawPath(icon.path, Paint()..color = color);
    canvas.drawPath(icon.path, paint);
  }

  @override
  bool shouldRepaint(_GlyphPainter old) => old.icon != icon || old.color != color || old.filled != filled;
}

/// An icon button with a 48-unit target and a spoken label.
class GlyphButton extends StatelessWidget {
  const GlyphButton(this.icon, {super.key, required this.label, required this.onPressed, this.color, this.filled = false});

  final RubriumIcon icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final bool filled;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: label,
        onPressed: onPressed,
        color: color,
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        icon: Glyph(icon, filled: filled),
      );
}

/// Parses the subset of SVG path syntax used above: M L H V C A Z, both cases.
Path parseSvgPath(String data) {
  final path = Path();
  final tokens = RegExp(r'[MLHVCAZmlhvcaz]|-?(?:\d+\.?\d*|\.\d+)').allMatches(data).map((m) => m.group(0)!).toList();
  var i = 0;
  var x = 0.0, y = 0.0, startX = 0.0, startY = 0.0;
  var command = 'M';
  double number() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (RegExp('[A-Za-z]').hasMatch(tokens[i])) command = tokens[i++];
    final relative = command == command.toLowerCase();
    final ox = relative ? x : 0.0, oy = relative ? y : 0.0;
    switch (command.toUpperCase()) {
      case 'M':
        x = ox + number();
        y = oy + number();
        path.moveTo(x, y);
        startX = x;
        startY = y;
        command = relative ? 'l' : 'L';
      case 'L':
        x = ox + number();
        y = oy + number();
        path.lineTo(x, y);
      case 'H':
        x = ox + number();
        path.lineTo(x, y);
      case 'V':
        y = oy + number();
        path.lineTo(x, y);
      case 'C':
        final x1 = ox + number(), y1 = oy + number(), x2 = ox + number(), y2 = oy + number();
        x = ox + number();
        y = oy + number();
        path.cubicTo(x1, y1, x2, y2, x, y);
      case 'A':
        final rx = number(), ry = number(), rotation = number();
        final large = number() != 0, sweep = number() != 0;
        x = ox + number();
        y = oy + number();
        path.arcToPoint(Offset(x, y), radius: Radius.elliptical(rx, ry), rotation: rotation * math.pi / 180, largeArc: large, clockwise: sweep);
      case 'Z':
        path.close();
        x = startX;
        y = startY;
    }
  }
  return path;
}
