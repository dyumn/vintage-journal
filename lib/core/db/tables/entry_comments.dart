import 'package:drift/drift.dart';
import 'package:vintage_journal/core/db/tables/entries.dart';

/// Plan §4 `entry_comments`: timestamped follow-up notes under an entry.
class EntryComments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get entryId => integer().references(Entries, #id)();
  TextColumn get body => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
