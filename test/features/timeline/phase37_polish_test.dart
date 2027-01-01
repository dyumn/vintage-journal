import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/core/db/repositories/entry_repository.dart';
import 'package:vintage_journal/core/theme/vintage_textures.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/backfill_strip.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/desktop_folio_top.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/entry_card.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/mobile_mood_checkin.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/timeline_header.dart';

import '../../core/db/test_support.dart';
import '../../helpers/pump_journal.dart';

void main() {
  testWidgets('desktop botanicals sit behind the folio with soft blends', (
    tester,
  ) async {
    final db = await pumpJournalApp(tester, surface: const Size(1440, 900));

    expect(
      find.byKey(const ValueKey('desktop-botanical-layer')),
      findsOneWidget,
    );
    for (final entry in <String, double>{
      'desktop-botanical-sprig': 340,
      'desktop-botanical-lavender': 300,
      'desktop-botanical-ginkgo': 260,
    }.entries) {
      final finder = find.byKey(ValueKey(entry.key));
      expect(finder, findsOneWidget);
      expect(tester.getSize(finder), Size(entry.value, entry.value));
      final opacity = tester.widget<Opacity>(
        find.descendant(of: finder, matching: find.byType(Opacity)),
      );
      expect(opacity.opacity, 0.12);
      final image = tester.widget<Image>(
        find.descendant(of: finder, matching: find.byType(Image)),
      );
      expect(image.colorBlendMode, BlendMode.multiply);
      final ancestors = find.ancestor(
        of: finder,
        matching: find.byType(IgnorePointer),
      );
      expect(ancestors, findsWidgets);
    }

    // The old small sprig stamp inside the date hero is gone.
    expect(
      find.descendant(
        of: find.byType(DesktopDateHero),
        matching: find.byType(BotanicalIllustration),
      ),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('spine-theme-toggle')));
    await tester.pumpAndSettle();
    for (final key in [
      'desktop-botanical-sprig',
      'desktop-botanical-lavender',
      'desktop-botanical-ginkgo',
    ]) {
      final finder = find.byKey(ValueKey(key));
      final opacity = tester.widget<Opacity>(
        find.descendant(of: finder, matching: find.byType(Opacity)),
      );
      expect(opacity.opacity, 0.10);
      final image = tester.widget<Image>(
        find.descendant(of: finder, matching: find.byType(Image)),
      );
      expect(image.colorBlendMode, BlendMode.screen);
    }
    expect(tester.takeException(), isNull);
    await drainJournal(tester, db);
  });

  testWidgets(
    'mobile home renders horizontal mood and backfill strips cleanly',
    (tester) async {
      final db = await createJournalDb();
      final id = await EntryRepository(db).insert(
        testEntry(
          title: 'A slow morning with warm tea',
          body:
              'Window light, a quiet page and a few soft lines about the day.',
          date: DateTime.now(),
          moodId: 1,
        ),
      );
      await pumpJournalApp(tester, database: db, surface: const Size(390, 844));

      expect(find.byType(TimelineHeader), findsOneWidget);
      expect(find.text(greetingFor(DateTime.now()).text), findsOneWidget);
      expect(find.text(headerDateLabel(DateTime.now())), findsOneWidget);
      expect(find.byTooltip('Search'), findsOneWidget);
      expect(find.byKey(const ValueKey('mobile-theme-toggle')), findsOneWidget);
      expect(find.text('Classic'), findsOneWidget);
      expect(find.text('Axis'), findsOneWidget);

      expect(find.byType(MobileMoodCheckin), findsOneWidget);
      final moodList = tester.widget<ListView>(
        find.byKey(const ValueKey('mobile-mood-strip')),
      );
      expect(moodList.scrollDirection, Axis.horizontal);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget.key is ValueKey<String> &&
              (widget.key! as ValueKey<String>).value.startsWith('mood-pill-'),
          skipOffstage: false,
        ),
        findsNWidgets(8),
      );

      expect(find.byType(BackfillStrip), findsOneWidget);
      final backfillList = tester.widget<ListView>(
        find.byKey(const ValueKey('mobile-backfill-list')),
      );
      expect(backfillList.scrollDirection, Axis.horizontal);
      expect(find.byType(ActionChip, skipOffstage: false), findsNWidgets(7));
      expect(
        tester
            .getSize(find.byKey(const ValueKey('mobile-backfill-list')))
            .height,
        lessThanOrEqualTo(40),
      );

      expect(find.byType(EntryCard), findsOneWidget);
      expect(find.text('A slow morning with warm tea'), findsOneWidget);
      expect(find.byKey(ValueKey('entry-card-$id')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await drainJournal(tester, db);
    },
  );

  testWidgets('desktop Templates button opens Templates & Inspiration', (
    tester,
  ) async {
    final db = await pumpJournalApp(tester, surface: const Size(1440, 900));

    expect(find.byKey(const ValueKey('desktop-templates')), findsOneWidget);
    expect(find.text('Templates'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('desktop-templates')));
    await pumpFor(tester, 300);

    expect(find.byKey(const ValueKey('templates-screen')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await drainJournal(tester, db);
  });

  testWidgets('mobile Templates button opens Templates & Inspiration', (
    tester,
  ) async {
    final db = await pumpJournalApp(tester, surface: const Size(390, 844));

    expect(find.byKey(const ValueKey('mobile-templates')), findsOneWidget);
    expect(find.byTooltip('Templates'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('mobile-templates')));
    await pumpFor(tester, 300);

    expect(find.byKey(const ValueKey('templates-screen')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await drainJournal(tester, db);
  });
}
