import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vintage_journal/core/theme/app_fonts.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';
import 'package:vintage_journal/core/theme/theme_settings.dart';

import '../../helpers/pump_journal.dart';

/// Phase 3.6 gate: vintage shadcn_ui theme in both modes and compact desktop
/// editor pickers that open and dismiss without exceptions.
void main() {
  testWidgets('ShadTheme follows vintage Light/Dark tokens and serif preset', (
    tester,
  ) async {
    final db = await pumpJournalApp(tester, surface: const Size(1440, 900));
    final folio = find.byKey(const ValueKey('desktop-folio'));
    expect(folio, findsOneWidget);

    var shad = ShadTheme.of(tester.element(folio));
    expect(shad.brightness, Brightness.light);
    expect(shad.colorScheme.background, const Color(0xFFF5F1E6));
    expect(shad.colorScheme.card, const Color(0xFFFDFBF7));
    expect(shad.colorScheme.muted, const Color(0xFFEFE9DA));
    expect(shad.colorScheme.border, const Color(0xFFE4DCC8));
    expect(shad.colorScheme.foreground, const Color(0xFF1E252B));
    expect(shad.colorScheme.mutedForeground, const Color(0xFF63696F));
    expect(shad.colorScheme.primary, const Color(0xFF4E6E5D));
    expect(shad.textTheme.p.fontFamily, AppFonts.baskervville);
    final radius = shad.radius.resolve(TextDirection.ltr).topLeft.x;
    expect(radius, inInclusiveRange(12, 16));

    final container = ProviderScope.containerOf(tester.element(folio));
    container
        .read(themeSettingsProvider.notifier)
        .setFontPreset(FontPreset.warmBookshop);
    await tester.pumpAndSettle();
    shad = ShadTheme.of(tester.element(folio));
    expect(shad.textTheme.p.fontFamily, AppFonts.sortsMillGoudy);
    expect(shad.textTheme.h1.fontFamily, AppFonts.sortsMillGoudy);

    await tester.tap(find.byKey(const ValueKey('spine-theme-toggle')));
    await tester.pumpAndSettle();
    shad = ShadTheme.of(tester.element(folio));
    expect(shad.brightness, Brightness.dark);
    expect(shad.colorScheme.background, const Color(0xFF171719));
    expect(shad.colorScheme.card, const Color(0xFF1E1E20));
    expect(shad.colorScheme.muted, const Color(0xFF26262A));
    expect(shad.colorScheme.border, const Color(0xFF2E2E34));
    expect(shad.colorScheme.foreground, const Color(0xFFE4E2DD));
    expect(shad.colorScheme.mutedForeground, const Color(0xFF9A9891));
    expect(shad.colorScheme.primary, const Color(0xFF7EA38F));

    await drainJournal(tester, db);
  });

  testWidgets('desktop editor pickers open compact and dismiss cleanly', (
    tester,
  ) async {
    final db = await pumpJournalApp(tester, surface: const Size(1440, 900));
    await tester.tap(find.byKey(const ValueKey('desktop-write-cta')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('entry-editor')), findsOneWidget);
    expect(
      ShadTheme.of(
        tester.element(find.byKey(const ValueKey('entry-editor'))),
      ).colorScheme.card,
      const Color(0xFFFDFBF7),
    );

    Future<void> verifyPicker({
      required Finder trigger,
      required Finder content,
      required bool outsideTap,
    }) async {
      await tester.tap(trigger);
      await pumpFor(tester);
      await tester.pumpAndSettle();
      if (find.byKey(const ValueKey('compact-picker')).evaluate().isEmpty) {
        // The notebook picker awaits a Drift stream before opening.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pumpAndSettle();
      }
      expect(find.byKey(const ValueKey('compact-picker')), findsOneWidget);
      expect(content, findsOneWidget);
      expect(
        tester.getSize(find.byKey(const ValueKey('compact-picker'))).width,
        lessThanOrEqualTo(420),
      );
      expect(tester.takeException(), isNull);

      if (outsideTap) {
        await tester.tapAt(const Offset(6, 6));
      } else {
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      }
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('compact-picker')), findsNothing);
      expect(tester.takeException(), isNull);
    }

    // Mood, Weather, Tags, Notebook, Text Style and Paper Tint pickers.
    await verifyPicker(
      trigger: find.byKey(const ValueKey('pill-mood')),
      content: find.byKey(const ValueKey('mood-1')),
      outsideTap: false,
    );
    await verifyPicker(
      trigger: find.byKey(const ValueKey('pill-weather')),
      content: find.byKey(const ValueKey('weather-sunny')),
      outsideTap: true,
    );
    await verifyPicker(
      trigger: find.byKey(const ValueKey('pill-tags')),
      content: find.byKey(const ValueKey('new-tag-input')),
      outsideTap: false,
    );
    await verifyPicker(
      trigger: find.byKey(const ValueKey('pill-notebook')),
      content: find.byKey(const ValueKey('notebook-1')),
      outsideTap: true,
    );
    await verifyPicker(
      trigger: find.byKey(const ValueKey('tool-textStyle')),
      content: find.byKey(const ValueKey('size-normal')),
      outsideTap: false,
    );
    await verifyPicker(
      trigger: find.byKey(const ValueKey('tool-paper')),
      content: find.byKey(const ValueKey('paper-parchment')),
      outsideTap: true,
    );

    expect(find.byKey(const ValueKey('entry-editor')), findsOneWidget);
    await drainJournal(tester, db);
  });
}
