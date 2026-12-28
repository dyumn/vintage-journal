import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';

/// Exposes the active [FontPreset] through the theme so widgets can resolve
/// role-specific behaviour a [TextStyle] cannot express (for example
/// upper-case tracked labels).
class VintageTypography extends ThemeExtension<VintageTypography> {
  const VintageTypography({required this.preset});

  /// The selected preset.
  final FontPreset preset;

  /// The preset of the theme enclosing [context].
  static VintageTypography of(BuildContext context) {
    return Theme.of(context).extension<VintageTypography>()!;
  }

  @override
  VintageTypography copyWith({FontPreset? preset}) {
    return VintageTypography(preset: preset ?? this.preset);
  }

  /// Typefaces cannot be interpolated, so the preset snaps at the midpoint
  /// of the theme animation.
  @override
  VintageTypography lerp(
    covariant ThemeExtension<VintageTypography>? other,
    double t,
  ) {
    if (other is! VintageTypography) return this;
    return t < 0.5 ? this : other;
  }
}
