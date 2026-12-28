import 'package:drift/drift.dart';
import 'package:vintage_journal/core/db/tables/entries.dart';

/// Plan §4 `tags`: many-to-many with entries through [EntryTags].
class Tags extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get colorHex => text().nullable()();
}

/// Plan §4 `entry_tags`.
class EntryTags extends Table {
  IntColumn get entryId => integer().references(Entries, #id)();
  IntColumn get tagId => integer().references(Tags, #id)();

  @override
  Set<Column> get primaryKey => {entryId, tagId};
}
