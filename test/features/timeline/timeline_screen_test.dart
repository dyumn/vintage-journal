import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/repositories/entry_repository.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/axis_entry_tile.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/entry_card.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/timeline_header.dart';

import '../../core/db/test_support.dart';
import '../../helpers/pump_journal.dart';

/// The feed scrolls lazily, so tests run on a tall surface and every card
/// stays on screen.
const Size tallSurface = Size(800, 1800);

void main() {
  testWidgets('greeting follows the time of day', (tester) async {
    expect(greetingFor(DateTime(2026, 12, 28, 8)).text, 'Good morning');
    expect(greetingFor(DateTime(2026, 12, 28, 14)).text, 'Good afternoon');
    expect(greetingFor(DateTime(2026, 12, 28, 21)).text, 'Good evening');
  });

  testWidgets('feed shows month dividers, cards and mood badges', (
    tester,
  ) async {
    final db = await createJournalDb();
    final entries = EntryRepository(db);
    await entries.insert(
      testEntry(
        title: 'A page, a pause',
        body: 'Window light.',
        date: DateTime(2026, 12, 27),
        moodId: 1,
      ),
    );
    await entries.insert(
      testEntry(title: 'A long walk', date: DateTime(2026, 11, 20)),
    );
    await pumpJournalApp(tester, database: db, surface: tallSurface);

    expect(find.text('DEC 2026'), findsOneWidget);
    expect(find.text('NOV 2026'), findsOneWidget);
    expect(find.byType(EntryCard), findsNWidgets(2));
    expect(find.text('A page, a pause'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(EntryCard), matching: find.text('Joy')),
      findsOneWidget,
    );
  });

  testWidgets('backfill strip lists blank days and collapses', (tester) async {
    final db = await createJournalDb();
    await EntryRepository(
      db,
    ).insert(testEntry(title: 'today', date: DateTime.now()));
    await pumpJournalApp(tester, database: db, surface: tallSurface);

    // Nothing written in the 7 days before today. The horizontal strip keeps
    // off-screen chips alive for smooth scrolling.
    expect(find.byType(ActionChip, skipOffstage: false), findsNWidgets(7));
    expect(find.text('Blank days are welcome here.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.expand_less));
    await pumpFor(tester);
    expect(find.byType(ActionChip, skipOffstage: false), findsNothing);
    expect(find.text('Blank days are welcome here.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.expand_more));
    await pumpFor(tester);
    expect(find.byType(ActionChip, skipOffstage: false), findsNWidgets(7));
  });

  testWidgets('favorite toggle and quick comment persist', (tester) async {
    final db = await createJournalDb();
    final entries = EntryRepository(db);
    final id = await entries.insert(
      testEntry(title: 'A page, a pause', date: DateTime(2026, 12, 27)),
    );
    await pumpJournalApp(tester, database: db, surface: tallSurface);

    await tester.ensureVisible(find.byTooltip('Favorite'));
    await pumpFor(tester, 100);
    await tester.tap(find.byTooltip('Favorite'));
    await pumpFor(tester);
    expect((await entries.getById(id))!.isFavorite, isTrue);
    expect(find.byTooltip('Remove favorite'), findsOneWidget);

    await tester.tap(find.byTooltip('Add comment'));
    await pumpFor(tester, 400); // sheet slides in + autofocus blink
    await tester.enterText(find.byType(TextField), 'Still true.');
    await tester.tap(find.text('Add comment'));
    await pumpFor(tester, 400); // sheet pops
    await pumpFor(tester, 100);
    expect(find.text('Still true.'), findsOneWidget);
    final comments = await db.select(db.entryComments).get();
    expect(comments.single.body, 'Still true.');
  });

  testWidgets('overflow menu: move notebook and move to Recycle Bin', (
    tester,
  ) async {
    final db = await createJournalDb();
    final entries = EntryRepository(db);
    final id = await entries.insert(
      testEntry(title: 'A page, a pause', date: DateTime(2026, 12, 27)),
    );
    await db
        .into(db.notebooks)
        .insert(
          NotebooksCompanion.insert(name: 'Trips', sortOrder: const Value(2)),
        );
    await pumpJournalApp(tester, database: db, surface: tallSurface);

    await tester.ensureVisible(find.byTooltip('More actions'));
    await pumpFor(tester, 100);
    await tester.tap(find.byTooltip('More actions'));
    await pumpFor(tester, 300); // menu opens
    await tester.tap(find.text('Move to notebook…'));
    await pumpFor(tester, 300); // sheet opens
    await tester.tap(find.text('Trips'));
    await pumpFor(tester, 300); // sheet closes
    expect((await entries.getById(id))!.notebookId, 2);

    await tester.tap(find.byTooltip('More actions'));
    await pumpFor(tester, 300); // menu opens
    await tester.tap(find.text('Move to Recycle Bin'));
    await pumpFor(tester, 300);
    expect(find.byType(EntryCard), findsNothing);
    expect(find.text('No entries yet'), findsOneWidget);
    expect((await entries.getById(id))!.deletedAt, isNotNull);
  });

  testWidgets('Classic vs Axis switch renders different layouts', (
    tester,
  ) async {
    final db = await createJournalDb();
    await EntryRepository(
      db,
    ).insert(testEntry(title: 'A page, a pause', date: DateTime(2026, 12, 27)));
    await pumpJournalApp(tester, database: db, surface: tallSurface);

    expect(find.byType(EntryCard), findsOneWidget);
    expect(find.byType(AxisEntryTile), findsNothing);

    await tester.tap(find.text('Profile').last);
    await pumpFor(tester);
    await tester.tap(find.text('Axis'));
    await pumpFor(tester);
    await tester.tap(find.text('Diary').last);
    await pumpFor(tester);

    expect(find.byType(AxisEntryTile), findsOneWidget);
    expect(find.byType(EntryCard), findsNothing);
  });
}
