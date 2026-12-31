import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vintage_journal/core/theme/app_text_theme.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

/// Maps the vintage design tokens onto shadcn_ui so selectively adopted
/// components (cards, badges, dialogs) match Parchment / Obsidian Matte and
/// always use the active serif font preset.
ShadThemeData buildShadTheme({
  required Brightness brightness,
  required FontPreset fontPreset,
}) {
  final colors = brightness == Brightness.dark
      ? VintageColors.obsidian
      : VintageColors.parchment;
  final onAccent = brightness == Brightness.dark
      ? VintageColors.obsidian.bgCanvas
      : VintageColors.parchment.bgSurface;
  final text = buildTextTheme(fontPreset, colors);
  final destructive = brightness == Brightness.dark
      ? const Color(0xFFB86B63)
      : const Color(0xFF8B3A3A);

  return ShadThemeData(
    brightness: brightness,
    radius: BorderRadius.circular(14),
    colorScheme: ShadColorScheme(
      background: colors.bgCanvas,
      foreground: colors.inkPrimary,
      card: colors.bgSurface,
      cardForeground: colors.inkPrimary,
      popover: colors.bgSurface,
      popoverForeground: colors.inkPrimary,
      primary: colors.accentPrimary,
      primaryForeground: onAccent,
      secondary: colors.bgElevated,
      secondaryForeground: colors.inkPrimary,
      muted: colors.bgElevated,
      mutedForeground: colors.inkSecondary,
      accent: colors.accentPrimary,
      accentForeground: onAccent,
      destructive: destructive,
      destructiveForeground: colors.bgSurface,
      border: colors.borderHairline,
      input: colors.borderHairline,
      ring: colors.accentPrimary,
      selection: Color.alphaBlend(
        colors.accentPrimary.withValues(alpha: 0.24),
        colors.bgSurface,
      ),
    ),
    textTheme: ShadTextTheme(
      family: fontPreset.bodyFamily,
      h1Large: text.displayLarge,
      h1: text.displayMedium,
      h2: text.displaySmall,
      h3: text.headlineSmall,
      h4: text.titleMedium,
      p: text.bodyMedium,
      blockquote: text.bodyLarge?.copyWith(fontStyle: FontStyle.italic),
      table: text.bodySmall,
      list: text.bodyMedium,
      lead: text.bodyLarge,
      large: text.titleMedium,
      small: text.labelSmall,
      muted: text.bodySmall?.copyWith(color: colors.inkSecondary),
    ),
  );
}

/// Hairline border for [ShadCard] surfaces, matching the 12px inner radius.
ShadBorder vintageCardBorder(VintageColors colors) {
  final side = ShadBorderSide(color: colors.borderHairline, width: 1);
  return ShadBorder(
    radius: BorderRadius.circular(VintageRadii.card),
    top: side,
    right: side,
    bottom: side,
    left: side,
  );
}

/// Shared elevation used by desktop ShadDialog pickers and folio surfaces.
List<BoxShadow> vintageSheetShadow(Brightness brightness) => [
  BoxShadow(
    color: Colors.black.withValues(
      alpha: brightness == Brightness.dark ? 0.42 : 0.12,
    ),
    blurRadius: 28,
    offset: const Offset(0, 10),
  ),
];

/// Card radius token exposed for scattered shadcn widgets.
BorderRadius get vintageCardRadius =>
    BorderRadius.circular(VintageRadii.card);
