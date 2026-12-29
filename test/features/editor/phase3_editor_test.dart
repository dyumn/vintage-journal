import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/app.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/navigation/app_router.dart';

import '../../helpers/pump_journal.dart';

/// Phase 3: editor, metadata pickers, templates & inspiration handoff.
void main() {
  testWidgets('create & save a new entry', (tester) async {
    final db = await pumpJournalApp(tester, surface: const Size(1080, 1920));
    final router = _routerOf(tester);
    router.push('/entry/new');
    await pumpFor(tester);

    expect(find.byKey(const ValueKey('entry-editor')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('editor-title')), 'First day');
    await pumpFor(tester);
    await tester.tap(find.byKey(const ValueKey('editor-save')));
    await pumpFor(tester);

    final rows = await db.select(db.entries).get();
    expect(rows, hasLength(1));
    expect(rows.single.title, 'First day');
    await drainJournal(tester, db);
  });

  testWidgets('edit an existing entry', (tester) async {
    final db = await pumpJournalApp(tester, surface: const Size(1080, 1920));
    await db.into(db.entries).insert(
      EntriesCompanion.insert(entryDate: DateTime(2026, 1, 5)),
    );
    final entry = await db.select(db.entries).getSingle();

    _routerOf(tester).push('/entry/${entry.id}');
    await pumpFor(tester);
    expect(find.text('Edit entry'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('editor-title')), 'Rewritten');
    await pumpFor(tester);
    await tester.tap(find.byKey(const ValueKey('editor-save')));
    await pumpFor(tester);

    final rows = await db.select(db.entries).get();
    final updated = rows.singleWhere((e) => e.id == entry.id);
    expect(updated.title, 'Rewritten');
    await drainJournal(tester, db);
  });

  testWidgets('metadata pickers: weather, tags, location', (tester) async {
    final db = await pumpJournalApp(tester, surface: const Size(1080, 1920));
    _routerOf(tester).push('/entry/new');
    await pumpFor(tester);

    // Weather sheet.
    await tester.tap(find.byKey(const ValueKey('pill-weather')));
    await pumpFor(tester);
    await tester.tap(find.byKey(const ValueKey('weather-sunny')));
    await pumpFor(tester);
    expect(find.text('Sunny'), findsWidgets);

    // Tags sheet: create a tag and attach it.
    await tester.tap(find.byKey(const ValueKey('pill-tags')));
    await pumpFor(tester);
    await tester.enterText(find.byKey(const ValueKey('new-tag-input')), 'travel');
    await tester.tap(find.byKey(const ValueKey('new-tag-add')));
    await pumpFor(tester);
    await tester.tap(find.byKey(const ValueKey('tags-done')));
    await pumpFor(tester);
    final tagNames = [
      for (final t in await db.select(db.tags).get()) t.name,
    ];
    expect(tagNames, contains('travel'));

    // Location dialog.
    await tester.tap(find.byKey(const ValueKey('pill-location')));
    await pumpFor(tester);
    await tester.enterText(find.byKey(const ValueKey('location-input')), 'Kyoto');
    await tester.tap(find.text('Done'));
    await pumpFor(tester);
    expect(find.text('Kyoto'), findsWidgets);

    await drainJournal(tester, db);
  });

  testWidgets('template Use hands off prefilled content to the editor', (
    tester,
  ) async {
    final db = await pumpJournalApp(tester, surface: const Size(1080, 1920));
    _routerOf(tester).push('/templates');
    await pumpFor(tester);

    await tester.tap(find.byKey(const ValueKey('template-use-1')));
    await pumpFor(tester);
    expect(find.byKey(const ValueKey('entry-editor')), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('editor-title')), 'From template');
    await tester.tap(find.byKey(const ValueKey('editor-save')));
    await pumpFor(tester);

    final row = await db.select(db.entries).getSingle();
    expect(row.title, 'From template');
    expect(row.bodyPlain, contains('Morning'));
    await drainJournal(tester, db);
  });

  testWidgets('inspiration multi-select hands prompts to the editor', (
    tester,
  ) async {
    final db = await pumpJournalApp(tester, surface: const Size(1080, 1920));
    _routerOf(tester).push('/templates');
    await pumpFor(tester);

    await tester.tap(find.text('Inspiration'));
    await pumpFor(tester);

    await tester.tap(
      find.byKey(
        const ValueKey('prompt-What did I understand today that was fuzzy yesterday?'),
      ),
    );
    await tester.tap(
      find.byKey(
        const ValueKey('prompt-What topic keeps pulling my attention back?'),
      ),
    );
    await pumpFor(tester);
    expect(find.text('Selected topics (2)'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('inspiration-write')));
    await pumpFor(tester);
    expect(find.byKey(const ValueKey('entry-editor')), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('editor-title')), 'Prompted');
    await tester.tap(find.byKey(const ValueKey('editor-save')));
    await pumpFor(tester);

    final row = await db.select(db.entries).getSingle();
    expect(row.title, 'Prompted');
    expect(row.bodyPlain, contains('What did I understand today'));
    await drainJournal(tester, db);
  });
}

dynamic _routerOf(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(VintageJournalApp)),
).read(routerProvider);
