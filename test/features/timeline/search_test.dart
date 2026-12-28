import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/core/db/repositories/entry_repository.dart';

import '../../core/db/test_support.dart';
import '../../helpers/pump_journal.dart';

void main() {
  testWidgets('search overlay: FTS query plus mood filter', (tester) async {
    final db = await createJournalDb();
    final entries = EntryRepository(db);
    await entries.insert(testEntry(
      title: 'Kitchen cinnamon',
      body: 'The kitchen smelled of cinnamon.',
      date: DateTime(2026, 12, 20),
      moodId: 1,
    ));
    await entries.insert(testEntry(
      title: 'A long walk',
      date: DateTime(2026, 12, 21),
    ));
    await pumpJournalApp(tester, database: db);

    await tester.tap(find.byTooltip('Search'));
    await pumpFor(tester, 400); // search route transition + autofocus blink
    expect(find.byType(TextField), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'cinnamon');
    await pumpFor(tester, 100);
    expect(find.text('Kitchen cinnamon'), findsOneWidget);
    expect(find.text('A long walk'), findsNothing);

    // Clearing the query falls back to every active entry.
    await tester.enterText(find.byType(TextField), '');
    await pumpFor(tester, 100);
    expect(find.text('A long walk'), findsOneWidget);

    // Mood filter narrows without a query.
    await tester.tap(find.byType(Chip).first);
    await pumpFor(tester, 400); // menu opens
    await tester.tap(find.text('Joy').last);
    await pumpFor(tester, 400); // menu closes
    await pumpFor(tester, 100);
    expect(find.text('Kitchen cinnamon'), findsOneWidget);
    expect(find.text('A long walk'), findsNothing);

    await tester.tap(find.byTooltip('Close'));
    await pumpFor(tester, 400);
    expect(find.byType(TextField), findsNothing);
  });
}
