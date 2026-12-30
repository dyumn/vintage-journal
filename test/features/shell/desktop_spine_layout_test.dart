import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_journal.dart';

void main() {
  testWidgets(
    'desktop 1440x900 spine stays full height across tabs and theme toggles',
    (tester) async {
      final db = await pumpJournalApp(tester, surface: const Size(1440, 900));
      const spineKey = ValueKey('desktop-spine');

      void expectFullHeightSpine() {
        final spine = find.byKey(spineKey);
        expect(spine, findsOneWidget);
        final rect = tester.getRect(spine);
        expect(rect.left, 0);
        expect(rect.top, 0);
        expect(rect.width, 220);
        expect(rect.height, 900);
        expect(rect.bottom, 900);
        expect(tester.takeException(), isNull);
      }

      expectFullHeightSpine();
      expect(
        tester.widget<Material>(find.byKey(spineKey)).color,
        const Color(0xFF2C3530),
      );

      for (final label in ['Calendar', 'Review', 'Profile', 'Diary']) {
        await tester.tap(find.byKey(ValueKey('spine-nav-$label')));
        await tester.pumpAndSettle();
        expectFullHeightSpine();
      }

      // Toggle Light -> Dark; spine and canvas switch to Obsidian.
      await tester.tap(find.byKey(const ValueKey('spine-theme-toggle')));
      await tester.pumpAndSettle();
      expectFullHeightSpine();
      expect(
        tester.widget<Material>(find.byKey(spineKey)).color,
        const Color(0xFF131315),
      );
      expect(
        Theme.of(tester.element(find.byKey(spineKey))).scaffoldBackgroundColor,
        const Color(0xFF171719),
      );

      for (final label in ['Calendar', 'Review', 'Profile', 'Diary']) {
        await tester.tap(find.byKey(ValueKey('spine-nav-$label')));
        await tester.pumpAndSettle();
        expectFullHeightSpine();
      }

      // Toggle Dark -> Light; spine and canvas switch back to Parchment.
      await tester.tap(find.byKey(const ValueKey('spine-theme-toggle')));
      await tester.pumpAndSettle();
      expectFullHeightSpine();
      expect(
        tester.widget<Material>(find.byKey(spineKey)).color,
        const Color(0xFF2C3530),
      );
      expect(
        Theme.of(tester.element(find.byKey(spineKey))).scaffoldBackgroundColor,
        const Color(0xFFF5F1E6),
      );

      await drainJournal(tester, db);
    },
  );
}
