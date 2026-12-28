import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/repositories/entry_repository.dart';
import 'package:vintage_journal/core/db/seed/seed_data.dart';

/// In-memory database for tests: real SQLite, no files.
AppDatabase openTestDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
}

/// Opens [db], seeds it and hands back an entry repository.
Future<EntryRepository> seededEntryRepository(AppDatabase db) async {
  await seedDatabase(db);
  return EntryRepository(db);
}

/// A companion for a new entry in notebook 1 on 27 December 2026.
EntriesCompanion testEntry({
  String title = '',
  String body = '',
  DateTime? date,
  int notebookId = 1,
  int? moodId,
}) {
  return EntriesCompanion.insert(
    notebookId: Value(notebookId),
    entryDate: date ?? DateTime(2026, 12, 27),
    title: Value(title),
    bodyPlain: Value(body),
    moodId: Value(moodId),
  );
}
