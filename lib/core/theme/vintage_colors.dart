import 'package:flutter/material.dart';

/// Design-system colour tokens (master plan section 1.1), carried as a
/// [ThemeExtension] so features read semantic names instead of raw hex values.
class VintageColors extends ThemeExtension<VintageColors> {
  const VintageColors({
    required this.bgCanvas,
    required this.bgSurface,
    required this.bgElevated,
    required this.borderHairline,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.accentPrimary,
    required this.spine,
    required this.onSpine,
  });

  /// Light Mode - Parchment.
  static const VintageColors parchment = VintageColors(
    bgCanvas: Color(0xFFF5F1E6),
    bgSurface: Color(0xFFFDFBF7),
    bgElevated: Color(0xFFEFE9DA),
    borderHairline: Color(0xFFE4DCC8),
    inkPrimary: Color(0xFF1E252B),
    inkSecondary: Color(0xFF63696F),
    accentPrimary: Color(0xFF4E6E5D),
    spine: Color(0xFF2C3530),
    onSpine: Color(0xFFF1EDE2),
  );

  /// Dark Mode - Obsidian Matte.
  static const VintageColors obsidian = VintageColors(
    bgCanvas: Color(0xFF171719),
    bgSurface: Color(0xFF1E1E20),
    bgElevated: Color(0xFF26262A),
    borderHairline: Color(0xFF2E2E34),
    inkPrimary: Color(0xFFE4E2DD),
    inkSecondary: Color(0xFF9A9891),
    accentPrimary: Color(0xFF7EA38F),
    spine: Color(0xFF131315),
    onSpine: Color(0xFFE4E2DD),
  );

  /// Primary app background.
  final Color bgCanvas;

  /// Entry cards, sheets, calendar container.
  final Color bgSurface;

  /// Pills, chips, hover states, secondary panels.
  final Color bgElevated;

  /// Card outlines, multi-year dividers, list separators.
  final Color borderHairline;

  /// Entry body, headings, dates.
  final Color inkPrimary;

  /// Metadata, weekdays, captions, placeholders.
  final Color inkSecondary;

  /// Primary CTA (`+`, `Save`), active toggles, streak fill.
  final Color accentPrimary;

  /// Desktop left cloth spine background.
  final Color spine;

  /// Ink used on top of [spine].
  final Color onSpine;

  /// The palette of the theme enclosing [context].
  static VintageColors of(BuildContext context) {
    return Theme.of(context).extension<VintageColors>()!;
  }

  @override
  VintageColors copyWith({
    Color? bgCanvas,
    Color? bgSurface,
    Color? bgElevated,
    Color? borderHairline,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? accentPrimary,
    Color? spine,
    Color? onSpine,
  }) {
    return VintageColors(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      bgSurface: bgSurface ?? this.bgSurface,
      bgElevated: bgElevated ?? this.bgElevated,
      borderHairline: borderHairline ?? this.borderHairline,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      accentPrimary: accentPrimary ?? this.accentPrimary,
      spine: spine ?? this.spine,
      onSpine: onSpine ?? this.onSpine,
    );
  }

  @override
  VintageColors lerp(
    covariant ThemeExtension<VintageColors>? other,
    double t,
  ) {
    if (other is! VintageColors) return this;
    return VintageColors(
      bgCanvas: Color.lerp(bgCanvas, other.bgCanvas, t)!,
      bgSurface: Color.lerp(bgSurface, other.bgSurface, t)!,
      bgElevated: Color.lerp(bgElevated, other.bgElevated, t)!,
      borderHairline: Color.lerp(borderHairline, other.borderHairline, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      accentPrimary: Color.lerp(accentPrimary, other.accentPrimary, t)!,
      spine: Color.lerp(spine, other.spine, t)!,
      onSpine: Color.lerp(onSpine, other.onSpine, t)!,
    );
  }
}
