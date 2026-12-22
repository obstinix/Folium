import 'dart:convert';
import 'dart:ui';

import 'package:folium_engine/folium_engine.dart';

class PageTheme {
  const PageTheme(this.id, this.name, this.paper, this.ink);
  final String id;
  final String name;
  final Color paper;
  final Color ink;

  bool get isDark => paper.computeLuminance() < 0.25;

  static const day = PageTheme('day', 'Day', Color(0xFFFFFFFF), Color(0xFF16191A));
  static const linen = PageTheme('linen', 'Linen', Color(0xFFF1F2EC), Color(0xFF1E2421));
  static const sepia = PageTheme('sepia', 'Sepia', Color(0xFFF3E7CF), Color(0xFF3F2F1E));
  static const dusk = PageTheme('dusk', 'Dusk', Color(0xFF26302C), Color(0xFFD3DBD5));
  static const night = PageTheme('night', 'Night', Color(0xFF000000), Color(0xFFA9B2AD));
  static const presets = [day, linen, sepia, dusk, night];
}

enum BookFont {
  literata('Literata', 'Literata'),
  charis('Charis', 'Charis SIL'),
  vollkorn('Vollkorn', 'Vollkorn'),
  atkinson('Atkinson', 'Atkinson'),
  openDyslexic('OpenDyslexic', 'OpenDyslexic');

  const BookFont(this.label, this.family);
  final String label;
  final String family;

  /// Charis is built into the engine only, so its name is shown in Literata.
  String get previewFamily => this == charis ? 'Literata' : family;
}

enum PageFlow { paged, scroll }

/// Everything a reader can adjust about the page.
class ReadingStyle {
  const ReadingStyle({
    this.themeId = 'linen',
    this.customPaper = 0xFFE4EBE0,
    this.customInk = 0xFF1D2A20,
    this.font = BookFont.literata,
    this.fontSize = 18,
    this.lineHeight = 1.5,
    this.paragraphSpacing = 0.4,
    this.margin = 26,
    this.justify = true,
    this.publisherStyles = true,
    this.flow = PageFlow.paged,
    this.brightness,
    this.tintDocuments = true,
    this.speechRate = 0.5,
  });

  final String themeId;
  final int customPaper, customInk;
  final BookFont font;
  final double fontSize, lineHeight, paragraphSpacing, margin;
  final bool justify, publisherStyles;
  final PageFlow flow;

  /// Null follows the system.
  final double? brightness;

  /// Applies the page theme to PDFs and other fixed pages too.
  final bool tintDocuments;
  final double speechRate;

  PageTheme get theme => PageTheme.presets.where((t) => t.id == themeId).firstOrNull ?? PageTheme('custom', 'Custom', Color(customPaper), Color(customInk));

  ReadingStyle copyWith({String? themeId, int? customPaper, int? customInk, BookFont? font, double? fontSize, double? lineHeight, double? paragraphSpacing, double? margin, bool? justify, bool? publisherStyles, PageFlow? flow, double? Function()? brightness, bool? tintDocuments, double? speechRate}) => ReadingStyle(
        themeId: themeId ?? this.themeId,
        customPaper: customPaper ?? this.customPaper,
        customInk: customInk ?? this.customInk,
        font: font ?? this.font,
        fontSize: fontSize ?? this.fontSize,
        lineHeight: lineHeight ?? this.lineHeight,
        paragraphSpacing: paragraphSpacing ?? this.paragraphSpacing,
        margin: margin ?? this.margin,
        justify: justify ?? this.justify,
        publisherStyles: publisherStyles ?? this.publisherStyles,
        flow: flow ?? this.flow,
        brightness: brightness == null ? this.brightness : brightness(),
        tintDocuments: tintDocuments ?? this.tintDocuments,
        speechRate: speechRate ?? this.speechRate,
      );

  /// Layout for a reflowable page of [size] whose text must stay clear of
  /// [insets] (status bar, cutouts and the page footer).
  PageLayout layoutFor(Size size, {required double top, required double bottom, required double sides}) {
    final t = theme;
    String hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final css = StringBuffer()
      ..write('@page{margin:${top.round()}px ${(margin + sides).round()}px ${bottom.round()}px}')
      ..write('body{font-family:"${font.family}",serif;line-height:$lineHeight;margin:0;padding:0;text-align:${justify ? 'justify' : 'left'}}')
      ..write('p,li,dd,blockquote{line-height:$lineHeight !important;text-align:${justify ? 'justify' : 'left'}}')
      ..write('p{margin-bottom:${paragraphSpacing}em !important}')
      ..write('h1,h2,h3,h4,h5,h6{text-align:left;line-height:1.25 !important}');
    if (publisherStyles) {
      // Headings sized for paper swamp a phone.
      css.write('h1{font-size:1.75em !important}h2{font-size:1.45em !important}h3{font-size:1.2em !important}');
      css.write('p,div,span,li,td,th,h1,h2,h3,h4,h5,h6,blockquote,em,i,b,strong,dt,dd,cite{color:${hex(t.ink)} !important;background-color:transparent !important}');
      if (font != BookFont.literata) css.write('p,div,span,li,td,blockquote{font-family:"${font.family}",serif !important}');
    }
    css.write('html,body{color:${hex(t.ink)} !important;background-color:${hex(t.paper)} !important}a{color:${t.isDark ? '#8AC9AE' : '#1B5843'} !important}');
    return PageLayout(width: size.width, height: size.height, fontSize: fontSize, publisherStyles: publisherStyles, css: css.toString());
  }

  String encode() => jsonEncode({
        'theme': themeId,
        'paper': customPaper,
        'ink': customInk,
        'font': font.name,
        'size': fontSize,
        'line': lineHeight,
        'paragraph': paragraphSpacing,
        'margin': margin,
        'justify': justify,
        'publisher': publisherStyles,
        'flow': flow.name,
        'brightness': brightness,
        'tint': tintDocuments,
        'speech': speechRate,
      });

  static ReadingStyle decode(String? source) {
    const base = ReadingStyle();
    if (source == null) return base;
    try {
      final m = jsonDecode(source) as Map<String, dynamic>;
      double number(String key, double fallback, double min, double max) => ((m[key] as num?)?.toDouble() ?? fallback).clamp(min, max);
      return ReadingStyle(
        themeId: m['theme'] as String? ?? base.themeId,
        customPaper: m['paper'] as int? ?? base.customPaper,
        customInk: m['ink'] as int? ?? base.customInk,
        font: BookFont.values.asNameMap()[m['font']] ?? base.font,
        fontSize: number('size', base.fontSize, 11, 40),
        lineHeight: number('line', base.lineHeight, 1.1, 2.4),
        paragraphSpacing: number('paragraph', base.paragraphSpacing, 0, 2),
        margin: number('margin', base.margin, 8, 72),
        justify: m['justify'] as bool? ?? base.justify,
        publisherStyles: m['publisher'] as bool? ?? base.publisherStyles,
        flow: PageFlow.values.asNameMap()[m['flow']] ?? base.flow,
        brightness: (m['brightness'] as num?)?.toDouble(),
        tintDocuments: m['tint'] as bool? ?? base.tintDocuments,
        speechRate: number('speech', base.speechRate, 0.1, 1),
      );
    } catch (_) {
      return base;
    }
  }
}
