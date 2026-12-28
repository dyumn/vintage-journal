import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

/// Builds the app [TextTheme] for [preset]. Every style is set explicitly so
/// the result is identical on every platform. Display, headline and title
/// styles use the display face, body styles the entry face and labels the
/// label face (master plan section 1.2).
TextTheme buildTextTheme(FontPreset preset, VintageColors colors) {
  final display = preset.displayFamily;
  final body = preset.bodyFamily;
  final label = preset.labelFamily;
  final ink = colors.inkPrimary;
  final muted = colors.inkSecondary;
  final tracked = preset.labelLetterSpacing;
  final labelSpacing = tracked > 0 ? tracked : 0.5;

  return TextTheme(
    // Display / covers / dates.
    displayLarge: _style(display, 52, 1.12, ink),
    displayMedium: _style(display, 40, 1.15, ink),
    displaySmall: _style(display, 32, 1.2, ink),
    headlineLarge: _style(display, 30, 1.2, ink),
    headlineMedium: _style(display, 26, 1.25, ink),
    headlineSmall: _style(display, 22, 1.3, ink),
    titleLarge: _style(display, 21, 1.3, ink),
    titleMedium: _style(display, 17, 1.35, ink),
    titleSmall: _style(display, 15, 1.35, ink),

    // Entry body. Weights stay regular here; bold/italic inside entries come
    // from the rich-text Delta and resolve to the bundled 700/italic files.
    bodyLarge: _style(body, 18, 1.65, ink),
    bodyMedium: _style(body, 15.5, 1.55, ink),
    bodySmall: _style(body, 13, 1.45, muted),

    // Small labels / eyebrows. No explicit colour on labelLarge so button and
    // chip foregrounds keep applying.
    labelLarge: _style(label, 14, 1.2, null, spacing: tracked),
    labelMedium: _style(label, 13.5, 1.2, muted, spacing: labelSpacing),
    labelSmall: _style(label, 12, 1.2, muted, spacing: labelSpacing),
  );
}

TextStyle _style(
  String family,
  double size,
  double height,
  Color? color, {
  double spacing = 0,
}) {
  return TextStyle(
    fontFamily: family,
    fontSize: size,
    height: height,
    color: color,
    letterSpacing: spacing,
  );
}
