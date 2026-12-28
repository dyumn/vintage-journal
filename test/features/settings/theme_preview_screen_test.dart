import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/core/theme/theme_settings.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/settings/presentation/theme_preview_screen.dart';
import 'package:vintage_journal/features/settings/presentation/theme_specimen.dart';

/// Phase 0 gate: the demo home screen switches Light/Dark and all four font
/// presets live, on both the desktop (wide) and phone (narrow) layout.
void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: ref.watch(appThemeDataProvider),
            home: const ThemePreviewScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  ThemeData themeOf(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(ThemeSpecimen)));

  testWidgets('defaults to Parchment with Antique Press', (tester) async {
    await pumpApp(tester);
    expect(themeOf(tester).brightness, Brightness.light);
    expect(
      themeOf(tester).extension<VintageColors>()?.bgCanvas,
      const Color(0xFFF5F1E6),
    );
    expect(themeOf(tester).textTheme.bodyLarge?.fontFamily, 'Baskervville');
  });

  testWidgets('switches Light/Dark and all four presets live', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(themeOf(tester).brightness, Brightness.dark);
    expect(
      themeOf(tester).extension<VintageColors>()?.bgCanvas,
      const Color(0xFF171719),
    );

    const expected = {
      '19th-Century Print': 'Old Standard TT',
      'Warm Bookshop': 'Sorts Mill Goudy',
      'Full Heirloom': 'IM Fell English',
      'Antique Press': 'Baskervville',
    };
    for (final entry in expected.entries) {
      await tester.tap(find.text(entry.key));
      await tester.pumpAndSettle();
      expect(
        themeOf(tester).textTheme.bodyLarge?.fontFamily,
        entry.value,
        reason: entry.key,
      );
    }
  });

  testWidgets('19th-Century Print renders upper-case tracked labels',
      (tester) async {
    await pumpApp(tester);
    expect(find.text('Sunday'), findsOneWidget);

    await tester.tap(find.text('19th-Century Print'));
    await tester.pumpAndSettle();
    expect(find.text('SUNDAY'), findsOneWidget);
    expect(themeOf(tester).textTheme.labelMedium?.letterSpacing,
        FontPreset.nineteenthCenturyPrint.labelLetterSpacing);
  });

  testWidgets('phone-width layout keeps every control reachable', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpApp(tester);
    for (final label in ['Light', 'Dark', ...FontPreset.values.map((p) => p.label)]) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Full Heirloom'));
    await tester.pumpAndSettle();
    expect(themeOf(tester).brightness, Brightness.dark);
    expect(themeOf(tester).textTheme.bodyLarge?.fontFamily, 'IM Fell English');
    expect(tester.takeException(), isNull);
  });
}
