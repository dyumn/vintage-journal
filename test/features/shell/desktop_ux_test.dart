import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/features/shell/presentation/app_bottom_bar.dart';
import 'package:vintage_journal/features/shell/presentation/app_rail.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/date_labels.dart';

import '../../helpers/pump_journal.dart';

void main() {
  testWidgets('desktop (1440x900) renders the three-pane vintage home', (
    tester,
  ) async {
    final db = await pumpJournalApp(tester, surface: const Size(1440, 900));

    expect(find.byKey(const ValueKey('desktop-home')), findsOneWidget);
    expect(find.byKey(const ValueKey('desktop-spine')), findsOneWidget);
    expect(find.byKey(const ValueKey('desktop-folio')), findsOneWidget);
    expect(find.byKey(const ValueKey('desktop-companion-rail')), findsOneWidget);
    expect(find.byType(AppBottomBar), findsNothing);

    // Left spine: monogram + Jan..Dec jumper.
    expect(find.text('Vintage Journal'), findsOneWidget);
    for (final month in ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']) {
      expect(find.text(month), findsWidgets, reason: 'missing $month');
    }

    // Center folio: date hero CTA + mood strip.
    expect(find.text("+ Write today's entry"), findsOneWidget);
    expect(find.text('How are you feeling?'), findsOneWidget);
    expect(find.byKey(const ValueKey('desktop-search')), findsOneWidget);

    // Right companion rail: memory, quote/On This Day, backfill card.
    expect(find.byKey(const ValueKey('desktop-memory-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('desktop-quote-card')), findsOneWidget);
    expect(find.byIcon(Icons.format_quote), findsWidgets);
    expect(find.text('A few days to return to'), findsOneWidget);
    expect(find.byKey(const ValueKey('desktop-backfill-card')), findsOneWidget);

    await drainJournal(tester, db);
  });

  testWidgets('mobile (390x844) keeps the 5-slot bottom bar', (tester) async {
    final db = await pumpJournalApp(tester, surface: const Size(390, 844));

    expect(find.byType(AppBottomBar), findsOneWidget);
    expect(find.byKey(const ValueKey('desktop-home')), findsNothing);
    for (final label in ['Diary', 'Calendar', 'Review', 'Profile']) {
      expect(find.text(label), findsWidgets, reason: 'missing $label');
    }
    // The raised centre `+` slot sits between Review and Profile (4 labels + +).
    expect(find.byType(NewEntryButton), findsOneWidget);

    await drainJournal(tester, db);
  });

  testWidgets('desktop editor (1440x900) centers a 780px folio + toolbar', (
    tester,
  ) async {
    final db = await pumpJournalApp(tester, surface: const Size(1440, 900));
    final today = DateTime.now();
    expect(today.year, greaterThan(2000));

    await tester.tap(find.byKey(const ValueKey('desktop-write-cta')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('entry-editor')), findsOneWidget);

    final folio = find.byKey(const ValueKey('editor-folio'));
    expect(folio, findsOneWidget);
    expect(tester.getSize(folio).width, lessThanOrEqualTo(820));

    final toolbar = find.byKey(const ValueKey('editor-toolbar'));
    expect(toolbar, findsOneWidget);
    expect(tester.getSize(toolbar).width, lessThanOrEqualTo(820));

    // Seven tools stay visible on desktop.
    for (final tool in ['textStyle', 'paper', 'lists', 'media', 'audio',
        'timestamp', 'align']) {
      expect(find.byKey(ValueKey('tool-$tool')), findsOneWidget);
    }

    // Desktop formatting picker opens as a compact dialog, not full-width.
    await tester.tap(find.byKey(const ValueKey('tool-paper')));
    await tester.pumpAndSettle();
    final paper = find.byKey(const ValueKey('paper-parchment'));
    expect(paper, findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('compact-picker'))).width,
      lessThanOrEqualTo(420),
    );
    await tester.tap(paper);
    await tester.pumpAndSettle();

    debugPrint('editor desktop verified ${monthLongName(today)}');
    await drainJournal(tester, db);
  });
}
