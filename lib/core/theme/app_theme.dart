import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/app_text_theme.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_typography.dart';

const StadiumBorder _pillShape = StadiumBorder();

/// Builds the app theme: Parchment (light) or Obsidian Matte (dark) colours
/// combined with one of the four vintage font presets.
ThemeData buildAppTheme({
  required Brightness brightness,
  required FontPreset fontPreset,
}) {
  final colors = brightness == Brightness.dark
      ? VintageColors.obsidian
      : VintageColors.parchment;
  final folioRadius = BorderRadius.circular(VintageRadii.folio);
  final cardRadius = BorderRadius.circular(VintageRadii.card);

  return ThemeData(
    brightness: brightness,
    colorScheme: _colorScheme(brightness, colors),
    scaffoldBackgroundColor: colors.bgCanvas,
    canvasColor: colors.bgCanvas,
    // Cards keep elevation 0 (below) so no tonal tint washes the paper.
    textTheme: buildTextTheme(fontPreset, colors),
    dividerColor: colors.borderHairline,
    dividerTheme: DividerThemeData(
      color: colors.borderHairline,
      space: 1,
      thickness: 1,
    ),
    cardTheme: CardThemeData(
      color: colors.bgSurface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: cardRadius,
        side: BorderSide(color: colors.borderHairline),
      ),
    ),
    filledButtonTheme: const FilledButtonThemeData(
      style: ButtonStyle(shape: WidgetStatePropertyAll(_pillShape)),
    ),
    elevatedButtonTheme: const ElevatedButtonThemeData(
      style: ButtonStyle(shape: WidgetStatePropertyAll(_pillShape)),
    ),
    outlinedButtonTheme: const OutlinedButtonThemeData(
      style: ButtonStyle(shape: WidgetStatePropertyAll(_pillShape)),
    ),
    textButtonTheme: const TextButtonThemeData(
      style: ButtonStyle(shape: WidgetStatePropertyAll(_pillShape)),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      backgroundColor: colors.bgElevated,
      side: BorderSide(color: colors.borderHairline),
      selectedColor: colors.bgElevated,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: cardRadius),
      enabledBorder: OutlineInputBorder(
        borderRadius: cardRadius,
        borderSide: BorderSide(color: colors.borderHairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: cardRadius,
        borderSide: BorderSide(color: colors.accentPrimary),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.bgSurface,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: folioRadius),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.bgSurface,
      modalBackgroundColor: colors.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(VintageRadii.folio)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: colors.bgSurface,
      shape: RoundedRectangleBorder(borderRadius: cardRadius),
    ),
    extensions: [colors, VintageTypography(preset: fontPreset)],
  );
}

/// Material colour scheme derived only from the section 1.1 tokens. Containers
/// the plan does not define are sage tints blended over the paper surfaces.
ColorScheme _colorScheme(Brightness brightness, VintageColors c) {
  final base = ColorScheme.fromSeed(
    seedColor: c.accentPrimary,
    brightness: brightness,
  );
  final onAccent = brightness == Brightness.dark
      ? VintageColors.obsidian.bgCanvas
      : VintageColors.parchment.bgSurface;

  return base.copyWith(
    primary: c.accentPrimary,
    onPrimary: onAccent,
    primaryContainer: Color.alphaBlend(
      c.accentPrimary.withValues(alpha: 0.18),
      c.bgElevated,
    ),
    onPrimaryContainer: c.inkPrimary,
    secondary: c.accentPrimary,
    onSecondary: onAccent,
    secondaryContainer: Color.alphaBlend(
      c.accentPrimary.withValues(alpha: 0.2),
      c.bgSurface,
    ),
    onSecondaryContainer: c.inkPrimary,
    surface: c.bgSurface,
    onSurface: c.inkPrimary,
    onSurfaceVariant: c.inkSecondary,
    surfaceContainerHighest: c.bgElevated,
    surfaceContainerHigh: c.bgElevated,
    surfaceContainer: c.bgCanvas,
    surfaceContainerLow: c.bgSurface,
    surfaceContainerLowest: c.bgSurface,
    outline: c.borderHairline,
    outlineVariant: c.borderHairline,
    inverseSurface: c.inkPrimary,
    onInverseSurface: c.bgCanvas,
  );
}
