import 'package:vintage_journal/core/theme/app_fonts.dart';

/// The four offline vintage typography presets (master plan section 1.2).
///
/// Each preset maps the three editorial roles - display/covers/dates, entry
/// body and small labels/eyebrows - onto one of the bundled font families.
enum FontPreset {
  /// Default. Antique display over a highly readable Baskerville body.
  antiquePress(
    'Antique Press',
    displayFamily: AppFonts.imFellEnglish,
    bodyFamily: AppFonts.baskervville,
    labelFamily: AppFonts.imFellEnglishSC,
  ),

  /// Single-family look with upper-case tracked labels.
  nineteenthCenturyPrint(
    '19th-Century Print',
    displayFamily: AppFonts.oldStandardTT,
    bodyFamily: AppFonts.oldStandardTT,
    labelFamily: AppFonts.oldStandardTT,
    labelUppercase: true,
    labelLetterSpacing: 2,
  ),

  /// Single-family old-style warmth.
  warmBookshop(
    'Warm Bookshop',
    displayFamily: AppFonts.sortsMillGoudy,
    bodyFamily: AppFonts.sortsMillGoudy,
    labelFamily: AppFonts.sortsMillGoudy,
  ),

  /// IM Fell throughout, small caps included.
  fullHeirloom(
    'Full Heirloom',
    displayFamily: AppFonts.imFellEnglish,
    bodyFamily: AppFonts.imFellEnglish,
    labelFamily: AppFonts.imFellEnglishSC,
  );

  const FontPreset(
    this.label, {
    required this.displayFamily,
    required this.bodyFamily,
    required this.labelFamily,
    this.labelUppercase = false,
    this.labelLetterSpacing = 0,
  });

  /// Preset selected on first launch.
  static const FontPreset defaultPreset = antiquePress;

  /// Display name shown in the Theme Design settings.
  final String label;

  /// Display / covers / dates.
  final String displayFamily;

  /// Entry body.
  final String bodyFamily;

  /// Small labels / eyebrows.
  final String labelFamily;

  /// Whether labels are rendered in upper case (19th-Century Print).
  final bool labelUppercase;

  /// Extra letter spacing (logical px) applied to label styles.
  final double labelLetterSpacing;
}
