import 'package:drift/drift.dart';
import 'package:vintage_journal/core/db/converters.dart';
import 'package:vintage_journal/core/db/entry_search_index.dart';
import 'package:vintage_journal/core/db/tables/app_settings.dart';
import 'package:vintage_journal/core/db/tables/entries.dart';
import 'package:vintage_journal/core/db/tables/entry_comments.dart';
import 'package:vintage_journal/core/db/tables/entry_media.dart';
import 'package:vintage_journal/core/db/tables/moods.dart';
import 'package:vintage_journal/core/db/tables/notebooks.dart';
import 'package:vintage_journal/core/db/tables/tags.dart';
import 'package:vintage_journal/core/db/tables/templates.dart';

export 'package:vintage_journal/core/db/tables/app_settings.dart';
export 'package:vintage_journal/core/db/tables/entries.dart';
export 'package:vintage_journal/core/db/tables/entry_comments.dart';
export 'package:vintage_journal/core/db/tables/entry_media.dart';
export 'package:vintage_journal/core/db/tables/moods.dart';
export 'package:vintage_journal/core/db/tables/notebooks.dart';
export 'package:vintage_journal/core/db/tables/tags.dart';
export 'package:vintage_journal/core/db/tables/templates.dart';

part 'app_database.g.dart';

/// Local-first store (plan §4): all text and metadata in one SQLite file.
/// Binary assets live outside the database, in `MediaStorage`.
@DriftDatabase(tables: [
  Notebooks,
  Entries,
  EntryMedia,
  EntryComments,
  Moods,
  Tags,
  EntryTags,
  Templates,
  AppSettings,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      for (final statement in entrySearchIndexStatements) {
        await customStatement(statement);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
