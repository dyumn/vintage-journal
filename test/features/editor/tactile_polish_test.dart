import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/core/theme/mood_symbols.dart';
import 'package:vintage_journal/core/theme/vintage_textures.dart';

import '../../helpers/pump_journal.dart';

/// Phase 3.7 gate: symbolic mood icons, borderless title and tactile textures.
void main() {
  test('all 8 moods map to 8 distinct symbolic icons', () {
    const labels = [
      'Joy',
      'Satisfied',
      'Not bad',
      'So-so',
      'Depressed',
      'Sad',
      'Unhappy',
      'Angry',
    ];
    final icons = {for (final label in labels) moodSymbolForLabel(label)};
    expect(icons, hasLength(8));
  });

  testWidgets('entry editor Title TextField has no outlined box', (
    tester,
  ) async {
    final db = await pumpJournalApp(tester, surface: const Size(1440, 900));
    await tester.tap(find.byKey(const ValueKey('desktop-write-cta')));
    await pumpFor(tester, 300);
    await pumpFor(tester);

    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('editor-title')),
    );
    final decoration = field.decoration!;
    expect(decoration.border, InputBorder.none);
    expect(decoration.enabledBorder, InputBorder.none);
    expect(decoration.focusedBorder, InputBorder.none);
    expect(decoration.contentPadding, EdgeInsets.zero);
    await drainJournal(tester, db);
  });

  testWidgets('tactile textures render cleanly in Light and Dark modes', (
    tester,
  ) async {
    final db = await pumpJournalApp(tester, surface: const Size(1440, 900));
    expect(find.byType(PaperGrainOverlay), findsWidgets);
    expect(find.byType(VNotchBookmarkRibbon), findsOneWidget);
    expect(find.byType(BotanicalIllustration), findsWidgets);
    expect(tester.takeException(), isNull);

    // Quiet moment illustration switches to the dark watercolour asset.
    expect(find.byKey(const ValueKey('quiet-moment-light')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('spine-theme-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('quiet-moment-dark')), findsOneWidget);
    expect(find.byType(PaperGrainOverlay), findsWidgets);
    expect(find.byType(VNotchBookmarkRibbon), findsOneWidget);
    expect(find.byType(BotanicalIllustration), findsWidgets);
    expect(tester.takeException(), isNull);

    await drainJournal(tester, db);
  });
}
