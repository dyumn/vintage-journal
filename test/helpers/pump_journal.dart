import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/app.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/database_providers.dart';
import 'package:vintage_journal/core/db/seed/seed_data.dart';

import '../core/db/test_support.dart';

/// Creates an in-memory, seeded database. Insert entries through it BEFORE
/// pumping the app so streams start with the data in place.
Future<AppDatabase> createJournalDb() async {
  final db = openTestDatabase();
  await seedDatabase(db);
  return db;
}

/// Boots the real app (router + shell) on [database].
Future<AppDatabase> pumpJournalApp(
  WidgetTester tester, {
  AppDatabase? database,
  Size? surface,
}) async {
  final db = database ?? await createJournalDb();
  if (surface != null) {
    tester.view.physicalSize = surface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWith((ref) async => db)],
      child: const VintageJournalApp(),
    ),
  );
  await tester.pumpAndSettle();
  return db;
}

/// Ends a widget test cleanly: unmounts the app so Riverpod cancels drift's
/// stream queries, then lets drift's deferred cleanup timers fire and closes
/// the database. Call as the LAST statement of every test that pumped the app
/// — the pending-timer check runs before tearDowns, inside the fake-async
/// zone.
Future<void> drainJournal(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
  await tester.pump(const Duration(milliseconds: 1));
  await db.close();
}

/// Lets stream updates land without waiting on the text-field cursor blink
/// (pumpAndSettle never settles while an autofocus field blinks).
Future<void> pumpFor(WidgetTester tester, [int ms = 150]) async {
  await tester.pump(Duration(milliseconds: ms));
  await tester.pump(Duration(milliseconds: ms));
}
