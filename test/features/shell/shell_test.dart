import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/features/shell/presentation/app_bottom_bar.dart';
import 'package:vintage_journal/features/shell/presentation/app_rail.dart';
import 'package:vintage_journal/features/timeline/presentation/search/search_screen.dart';

import '../../helpers/pump_journal.dart';

void main() {
  testWidgets('desktop (>= 720 px): left rail with + New Entry and stubs',
      (tester) async {
    await pumpJournalApp(tester); // default 800x600 surface is wide

    expect(find.byType(AppRail), findsOneWidget);
    expect(find.byType(AppBottomBar), findsNothing);
    expect(find.text('New Entry'), findsOneWidget);

    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    expect(find.text('Arrives in Phase 4'), findsOneWidget);

    await tester.tap(find.text('Review').last);
    await tester.pumpAndSettle();
    expect(find.text('Arrives in Phase 5'), findsOneWidget);

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('Theme design'), findsOneWidget);

    await tester.tap(find.text('Diary').last);
    await tester.pumpAndSettle();
    expect(find.byType(AppRail), findsOneWidget);
  });

  testWidgets('mobile (< 720 px): five-slot bottom bar with raised +',
      (tester) async {
    await pumpJournalApp(tester, surface: const Size(500, 900));

    expect(find.byType(AppBottomBar), findsOneWidget);
    expect(find.byType(AppRail), findsNothing);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    for (final label in ['Diary', 'Calendar', 'Review', 'Profile']) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    expect(find.text('Arrives in Phase 4'), findsOneWidget);

    await tester.tap(find.text('Diary'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('For today'), findsOneWidget);
  });

  testWidgets('desktop shortcuts: Ctrl+K opens search, Ctrl+N new entry',
      (tester) async {
    await pumpJournalApp(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    // The search field autofocuses; its blinking cursor never settles.
    await pumpFor(tester, 400);
    expect(find.byType(SearchScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await pumpFor(tester, 400);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.text('For today'), findsOneWidget);
  });
}
