import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/core/db/repositories/entry_repository.dart';
import 'package:vintage_journal/core/theme/theme_settings.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/desktop_daily_prompt.dart';

import '../../core/db/test_support.dart';
import '../../helpers/pump_journal.dart';

/// Phase 3.7 UX audit polish: shared desktop folio, earlier entries, rotating
/// Daily Prompt, single editor Mood control, Zen mode and theme shortcut.
void main() {
  testWidgets('Profile desktop folio constrains width at 1440x900', (
    tester,
  ) async {
    final db = await pumpJournalApp(tester, surface: const Size(1440, 900));

    await tester.tap(find.text('Profile').last);
    await pumpFor(tester, 300);

    final folio = find.byKey(const ValueKey('profile-folio'));
    expect(folio, findsOneWidget);
    expect(tester.getSize(folio).width, lessThanOrEqualTo(860));
    expect(tester.takeException(), isNull);
    await drainJournal(tester, db);
  });

  testWidgets('Desktop Home shows earlier entries and a calm Daily Prompt', (
    tester,
  ) async {
    final db = await createJournalDb();
    final now = DateTime.now();
    final otherDay = now.day > 1 ? now.day - 1 : now.day + 1;
    final id = await EntryRepository(db).insert(
      testEntry(
        title: 'Earlier page',
        body: 'A quiet afternoon remembered from earlier this month.',
        date: DateTime(now.year, now.month, otherDay),
      ),
    );
    await pumpJournalApp(tester, database: db, surface: const Size(1440, 900));

    expect(find.text('Earlier this month'), findsOneWidget);
    expect(find.byKey(ValueKey('desktop-entry-$id')), findsOneWidget);
    expect(find.text('Earlier page'), findsOneWidget);

    final promptFinder = find.byKey(const ValueKey('desktop-daily-prompt'));
    expect(promptFinder, findsOneWidget);
    final prompt = tester.widget<Text>(promptFinder).data;
    expect(dailyPrompts, contains(prompt));
    expect(dailyPrompts.length, greaterThanOrEqualTo(20));
    expect(find.byKey(const ValueKey('desktop-prompt-shuffle')), findsNothing);
    expect(find.byTooltip('Another prompt'), findsNothing);
    expect(find.byTooltip('Write from this prompt'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await drainJournal(tester, db);
  });

  testWidgets('Editor word count, single Mood control and Zen mode toggle', (
    tester,
  ) async {
    final db = await pumpJournalApp(tester, surface: const Size(1440, 900));

    await tester.tap(find.byKey(const ValueKey('desktop-write-cta')));
    await pumpFor(tester, 300);

    expect(find.byKey(const ValueKey('editor-status')), findsOneWidget);
    expect(find.text('0 words · Draft'), findsOneWidget);

    // Exactly one Mood control inside the folio (inline symbols + trigger).
    expect(find.byKey(const ValueKey('pill-mood')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith(
              'editor-inline-mood-',
            ),
      ),
      findsNWidgets(8),
    );

    await tester.enterText(
      find.byKey(const ValueKey('editor-title')),
      'A quiet morning',
    );
    await pumpFor(tester, 150);
    expect(find.text('3 words · Draft'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('editor-zen-toggle')));
    await pumpFor(tester, 300);
    expect(find.byKey(const ValueKey('editor-metadata')), findsNothing);
    expect(find.byKey(const ValueKey('editor-toolbar')), findsNothing);
    expect(find.byTooltip('Zen mode'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('editor-zen-toggle')));
    await pumpFor(tester, 300);
    expect(find.byKey(const ValueKey('editor-metadata')), findsOneWidget);
    expect(find.byKey(const ValueKey('editor-toolbar')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await drainJournal(tester, db);
  });

  testWidgets('Ctrl+Shift+D toggles Light and Dark theme', (tester) async {
    final db = await pumpJournalApp(tester, surface: const Size(1440, 900));
    final container = ProviderScope.containerOf(
      tester.element(find.byKey(const ValueKey('desktop-folio'))),
    );
    expect(container.read(themeSettingsProvider).brightness, Brightness.light);

    Future<void> toggle() async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await pumpFor(tester, 300);
    }

    await toggle();
    expect(container.read(themeSettingsProvider).brightness, Brightness.dark);
    await toggle();
    expect(container.read(themeSettingsProvider).brightness, Brightness.light);
    expect(tester.takeException(), isNull);
    await drainJournal(tester, db);
  });
}
