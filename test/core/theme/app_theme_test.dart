import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/core/theme/app_fonts.dart';
import 'package:vintage_journal/core/theme/app_theme.dart';
import 'package:vintage_journal/core/theme/book_cloth.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_typography.dart';

/// WCAG 2.1 contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return la < lb ? (lb + 0.05) / (la + 0.05) : (la + 0.05) / (lb + 0.05);
}

void main() {
  group('font presets (plan 1.2)', () {
    test('there are exactly four, Antique Press first and default', () {
      expect(FontPreset.values.length, 4);
      expect(FontPreset.defaultPreset, FontPreset.antiquePress);
      expect(
        FontPreset.values.map((p) => p.label),
        [
          'Antique Press',
          '19th-Century Print',
          'Warm Bookshop',
          'Full Heirloom',
        ],
      );
    });

    test('Antique Press: IM Fell display, Baskervville body, SC labels', () {
      const p = FontPreset.antiquePress;
      expect(p.displayFamily, AppFonts.imFellEnglish);
      expect(p.bodyFamily, AppFonts.baskervville);
      expect(p.labelFamily, AppFonts.imFellEnglishSC);
      expect(p.labelUppercase, isFalse);
    });

    test('19th-Century Print: Old Standard TT, upper-case tracked labels', () {
      const p = FontPreset.nineteenthCenturyPrint;
      expect(p.displayFamily, AppFonts.oldStandardTT);
      expect(p.bodyFamily, AppFonts.oldStandardTT);
      expect(p.labelFamily, AppFonts.oldStandardTT);
      expect(p.labelUppercase, isTrue);
      expect(p.labelLetterSpacing, greaterThan(0));
    });

    test('Warm Bookshop: Sorts Mill Goudy throughout', () {
      const p = FontPreset.warmBookshop;
      expect(p.displayFamily, AppFonts.sortsMillGoudy);
      expect(p.bodyFamily, AppFonts.sortsMillGoudy);
      expect(p.labelFamily, AppFonts.sortsMillGoudy);
    });

    test('Full Heirloom: IM Fell throughout with SC labels', () {
      const p = FontPreset.fullHeirloom;
      expect(p.displayFamily, AppFonts.imFellEnglish);
      expect(p.bodyFamily, AppFonts.imFellEnglish);
      expect(p.labelFamily, AppFonts.imFellEnglishSC);
    });
  });

  group('book cloth swatches (plan 1.1)', () {
    test('match the seven accentBookCloth values', () {
      expect(BookCloth.values.length, 7);
      expect(BookCloth.slate.color, const Color(0xFF4E7496));
      expect(BookCloth.olive.color, const Color(0xFF647247));
      expect(BookCloth.espresso.color, const Color(0xFF5C4332));
      expect(BookCloth.oxblood.color, const Color(0xFF6B3636));
      expect(BookCloth.charcoal.color, const Color(0xFF2C2B29));
      expect(BookCloth.rose.color, const Color(0xFFD9B6B6));
      expect(BookCloth.cream.color, const Color(0xFFECE7DB));
      expect(BookCloth.rose.label, 'Rose');
    });

    test('imprint ink stays readable on every cloth', () {
      for (final cloth in BookCloth.values) {
        expect(
          _contrast(cloth.imprint, cloth.color),
          greaterThanOrEqualTo(3),
          reason: cloth.name,
        );
      }
    });
  });

  group('buildAppTheme', () {
    for (final brightness in Brightness.values) {
      for (final preset in FontPreset.values) {
        final theme = buildAppTheme(brightness: brightness, fontPreset: preset);

        test('${brightness.name} x ${preset.label}: text roles map to preset',
            () {
          final text = theme.textTheme;
          for (final style in [
            text.displayLarge,
            text.headlineLarge,
            text.titleMedium,
          ]) {
            expect(style?.fontFamily, preset.displayFamily);
          }
          for (final style in [text.bodyLarge, text.bodyMedium, text.bodySmall]) {
            expect(style?.fontFamily, preset.bodyFamily);
          }
          for (final style in [text.labelLarge, text.labelMedium, text.labelSmall]) {
            expect(style?.fontFamily, preset.labelFamily);
          }
          expect(
            theme.extension<VintageTypography>()?.preset,
            preset,
          );
        });
      }
    }

    test('Parchment drives the light theme', () {
      const p = VintageColors.parchment;
      final theme = buildAppTheme(
        brightness: Brightness.light,
        fontPreset: FontPreset.antiquePress,
      );
      expect(theme.extension<VintageColors>(), p);
      expect(theme.scaffoldBackgroundColor, p.bgCanvas);
      expect(theme.colorScheme.surface, p.bgSurface);
      expect(theme.colorScheme.primary, p.accentPrimary);
      expect(theme.colorScheme.onSurface, p.inkPrimary);
      expect(theme.colorScheme.outline, p.borderHairline);
      expect(theme.cardTheme.color, p.bgSurface);
      expect(theme.cardTheme.elevation, 0);
      expect(theme.dividerColor, p.borderHairline);
    });

    test('Obsidian Matte drives the dark theme', () {
      const p = VintageColors.obsidian;
      final theme = buildAppTheme(
        brightness: Brightness.dark,
        fontPreset: FontPreset.antiquePress,
      );
      expect(theme.extension<VintageColors>(), p);
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, const Color(0xFF171719));
      expect(theme.colorScheme.primary, const Color(0xFF7EA38F));
    });

    test('text meets WCAG AA on every paper surface in both modes', () {
      for (final p in [VintageColors.parchment, VintageColors.obsidian]) {
        for (final paper in [p.bgCanvas, p.bgSurface, p.bgElevated]) {
          expect(_contrast(p.inkPrimary, paper), greaterThanOrEqualTo(4.5),
              reason: '${p.accentPrimary} ink on $paper');
          expect(_contrast(p.inkSecondary, paper), greaterThanOrEqualTo(4.5),
              reason: 'muted ink on $paper');
          expect(_contrast(p.accentPrimary, paper), greaterThanOrEqualTo(4.5),
              reason: 'accent on $paper');
        }
        final theme = buildAppTheme(
          brightness: p == VintageColors.obsidian
              ? Brightness.dark
              : Brightness.light,
          fontPreset: FontPreset.antiquePress,
        );
        expect(
          _contrast(theme.colorScheme.onPrimary, theme.colorScheme.primary),
          greaterThanOrEqualTo(4.5),
        );
      }
    });
  });
}
