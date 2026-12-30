import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/database_connection.dart';
import 'package:vintage_journal/core/db/repositories/entry_repository.dart';
import 'package:vintage_journal/core/db/repositories/journal_stores.dart';
import 'package:vintage_journal/core/db/repositories/mood_repository.dart';
import 'package:vintage_journal/core/db/repositories/notebook_repository.dart';
import 'package:vintage_journal/core/db/repositories/settings_repository.dart';
import 'package:vintage_journal/core/db/repositories/tag_repository.dart';
import 'package:vintage_journal/core/db/repositories/template_repository.dart';
import 'package:vintage_journal/core/db/seed/seed_data.dart';
import 'package:vintage_journal/core/storage/storage_providers.dart';

/// SQLite file inside `<app_data>` (plan §4).
const String databaseFileName = 'journal.db';

/// The opened, migrated and seeded journal database.
///
/// Windows / Android: a background-isolate connection to `journal.db`.
/// Web: `openAppDatabase` throws `UnsupportedError`, so this provider fails
/// cleanly there and never touches the Chrome verification build.
final appDatabaseProvider = FutureProvider<AppDatabase>((ref) async {
  final appDataPath = await ref.watch(appDataPathProvider.future);
  final db = AppDatabase(
    openAppDatabase(p.join(appDataPath, databaseFileName)),
  );
  ref.onDispose(db.close);
  await seedDatabase(db);
  return db;
});

final entryRepositoryProvider = FutureProvider<EntryStore>(
  (ref) async => EntryRepository(await ref.watch(appDatabaseProvider.future)),
);

final notebookRepositoryProvider = FutureProvider<NotebookStore>(
  (ref) async => NotebookRepository(await ref.watch(appDatabaseProvider.future)),
);

final moodRepositoryProvider = FutureProvider<MoodStore>(
  (ref) async => MoodRepository(await ref.watch(appDatabaseProvider.future)),
);

final tagRepositoryProvider = FutureProvider<TagStore>(
  (ref) async => TagRepository(await ref.watch(appDatabaseProvider.future)),
);

final templateRepositoryProvider = FutureProvider<TemplateStore>(
  (ref) async => TemplateRepository(await ref.watch(appDatabaseProvider.future)),
);

final settingsRepositoryProvider = FutureProvider<SettingsStore>(
  (ref) async => SettingsRepository(await ref.watch(appDatabaseProvider.future)),
);
