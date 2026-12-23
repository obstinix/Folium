import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Rubrium's palette: black on white, as in a book, with red kept for your place
/// in it and for warnings.
class RubriumColors extends ThemeExtension<RubriumColors> {
  const RubriumColors({
    required this.ground,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.hairline,
    required this.accent,
    required this.onAccent,
    required this.ribbon,
  });

  static const light = RubriumColors(
    ground: Color(0xFFF5F5F6),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF151417),
    muted: Color(0xFF5D5A62),
    hairline: Color(0xFFDBD9DF),
    accent: Color(0xFF151417),
    onAccent: Color(0xFFFFFFFF),
    ribbon: Color(0xFFD02414),
  );

  static const dark = RubriumColors(
    ground: Color(0xFF111013),
    surface: Color(0xFF1B1A1E),
    ink: Color(0xFFEFEDEA),
    muted: Color(0xFFA3A0A8),
    hairline: Color(0xFF302E35),
    accent: Color(0xFFEFEDEA),
    onAccent: Color(0xFF151417),
    ribbon: Color(0xFFFF6A5A),
  );

  final Color ground, surface, ink, muted, hairline, accent, onAccent, ribbon;

  @override
  RubriumColors copyWith() => this;

  @override
  RubriumColors lerp(RubriumColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return RubriumColors(
      ground: mix(ground, other.ground),
      surface: mix(surface, other.surface),
      ink: mix(ink, other.ink),
      muted: mix(muted, other.muted),
      hairline: mix(hairline, other.hairline),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      ribbon: mix(ribbon, other.ribbon),
    );
  }
}

/// Spacing scale. Screen edges use [gutter].
abstract final class Space {
  static const double xs = 4, s = 8, m = 12, l = 16, xl = 24, xxl = 40;
  static const double gutter = 20;
}

abstract final class Motion {
  static const quick = Duration(milliseconds: 160);
  static const settle = Duration(milliseconds: 240);
  static const curve = Curves.easeOutCubic;
}

extension RubriumTheme on BuildContext {
  RubriumColors get colors => Theme.of(this).extension<RubriumColors>()!;
  TextTheme get type => Theme.of(this).textTheme;
}

/// Controls that sit on a page borrow its paper and inks.
RubriumColors pageColors(Color paper, Color ink, [Color? second]) {
  final base = paper.computeLuminance() < 0.25 ? RubriumColors.dark : RubriumColors.light;
  Color mix(double t) => Color.lerp(paper, ink, t)!;
  return RubriumColors(
    ground: paper,
    surface: paper,
    ink: ink,
    muted: mix(0.7),
    hairline: mix(0.16),
    accent: second ?? base.accent,
    onAccent: second == null ? base.onAccent : paper,
    ribbon: base.ribbon,
  );
}

ThemeData buildTheme(Brightness brightness, [RubriumColors? palette]) {
  final c = palette ?? (brightness == Brightness.light ? RubriumColors.light : RubriumColors.dark);
  TextStyle ui(double size, FontWeight weight, {Color? color, double height = 1.35}) =>
      TextStyle(fontFamily: 'Atkinson', fontSize: size, fontWeight: weight, color: color ?? c.ink, height: height, letterSpacing: 0);
  TextStyle display(double size, {double height = 1.2}) =>
      TextStyle(fontFamily: 'LiterataDisplay', fontSize: size, fontWeight: FontWeight.w600, color: c.ink, height: height, letterSpacing: -0.01 * size);

  final text = TextTheme(
    headlineLarge: display(32, height: 1.15),
    headlineMedium: display(24),
    headlineSmall: display(20),
    titleLarge: display(18, height: 1.25),
    titleMedium: ui(16, FontWeight.w600),
    titleSmall: ui(14, FontWeight.w600),
    bodyLarge: ui(16, FontWeight.w400, height: 1.5),
    bodyMedium: ui(14.5, FontWeight.w400, height: 1.45),
    bodySmall: ui(13, FontWeight.w400, color: c.muted),
    labelLarge: ui(15, FontWeight.w600),
    labelMedium: ui(13, FontWeight.w600),
    labelSmall: ui(12, FontWeight.w400, color: c.muted),
  );
  final scheme = ColorScheme.fromSeed(seedColor: c.accent, brightness: brightness, dynamicSchemeVariant: DynamicSchemeVariant.monochrome).copyWith(
    primary: c.accent,
    onPrimary: c.onAccent,
    secondaryContainer: Color.alphaBlend(c.accent.withValues(alpha: 0.14), c.surface),
    onSecondaryContainer: c.ink,
    surface: c.surface,
    onSurface: c.ink,
    onSurfaceVariant: c.muted,
    surfaceTint: Colors.transparent,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.surface,
    surfaceContainerHigh: c.surface,
    outline: c.muted,
    outlineVariant: c.hairline,
    error: c.ribbon,
  );
  const shape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8)));
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    extensions: [c],
    fontFamily: 'Atkinson',
    textTheme: text,
    scaffoldBackgroundColor: c.ground,
    canvasColor: c.ground,
    splashFactory: InkSparkle.splashFactory,
    dividerTheme: DividerThemeData(color: c.hairline, thickness: 1, space: 1),
    iconTheme: IconThemeData(color: c.ink, size: 24),
    appBarTheme: AppBarTheme(
      backgroundColor: c.ground,
      foregroundColor: c.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 4,
      titleTextStyle: text.headlineSmall,
      systemOverlayStyle: systemBars(brightness),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.ground,
      elevation: 0,
      height: 64,
      indicatorColor: scheme.secondaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => ui(12, FontWeight.w600, color: s.contains(WidgetState.selected) ? c.ink : c.muted)),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(size: 24, color: s.contains(WidgetState.selected) ? c.accent : c.muted)),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: c.ground,
      indicatorColor: scheme.secondaryContainer,
      selectedIconTheme: IconThemeData(color: c.accent),
      unselectedIconTheme: IconThemeData(color: c.muted),
      selectedLabelTextStyle: text.labelMedium,
      unselectedLabelTextStyle: text.labelSmall,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: shape, minimumSize: const Size(48, 48), textStyle: text.labelLarge),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: shape,
        minimumSize: const Size(48, 48),
        textStyle: text.labelLarge,
        foregroundColor: c.ink,
        side: BorderSide(color: c.hairline),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(shape: shape, minimumSize: const Size(48, 48), textStyle: text.labelLarge, foregroundColor: c.accent),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      modalBackgroundColor: c.surface,
      elevation: 0,
      showDragHandle: true,
      dragHandleColor: c.hairline,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(14))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      elevation: 3,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
      titleTextStyle: text.headlineSmall,
      contentTextStyle: text.bodyMedium,
    ),
    popupMenuTheme: PopupMenuThemeData(color: c.surface, elevation: 3, shape: shape, textStyle: text.bodyMedium),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.ink,
      contentTextStyle: ui(14.5, FontWeight.w400, color: c.ground),
      actionTextColor: brightness == Brightness.light ? RubriumColors.dark.accent : RubriumColors.light.accent,
      shape: shape,
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.gutter),
      titleTextStyle: text.bodyLarge,
      subtitleTextStyle: text.bodySmall,
      iconColor: c.muted,
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: c.accent,
      inactiveTrackColor: c.hairline,
      thumbColor: c.accent,
      trackHeight: 3,
      overlayColor: c.accent.withValues(alpha: 0.12),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: brightness == Brightness.light ? c.surface : c.ground,
      hintStyle: ui(16, FontWeight.w400, color: c.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: c.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: c.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: c.accent, width: 2),
      ),
    ),
  );
}

SystemUiOverlayStyle systemBars(Brightness brightness) {
  final icons = brightness == Brightness.light ? Brightness.dark : Brightness.light;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarBrightness: brightness,
    statusBarIconBrightness: icons,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: icons,
    systemNavigationBarContrastEnforced: false,
  );
}
