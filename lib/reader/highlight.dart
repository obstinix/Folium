import 'package:material_ui/material_ui.dart';

/// Marker colours. The stored name is stable; the shade follows the page.
enum HighlightColor {
  straw('Yellow', Color(0xFFFFE27A), Color(0xFF51420D)),
  leaf('Green', Color(0xFFBFE6B4), Color(0xFF254B2A)),
  sky('Blue', Color(0xFFB9DDF5), Color(0xFF204762)),
  rose('Pink', Color(0xFFF8C3CB), Color(0xFF6E3340));

  const HighlightColor(this.label, this.onLight, this.onDark);
  final String label;
  final Color onLight, onDark;

  static HighlightColor of(String? name) => values.asNameMap()[name] ?? straw;
  Color on({required bool dark}) => dark ? onDark : onLight;
}
