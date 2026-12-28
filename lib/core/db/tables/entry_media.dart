import 'package:drift/drift.dart';
import 'package:vintage_journal/core/db/tables/entries.dart';

/// Plan §4 `entry_media`: photo / video / audio attachments.
@DataClassName('EntryMediaItem')
class EntryMedia extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get entryId => integer().references(Entries, #id)();
  TextColumn get type => text()(); // photo | video | audio
  TextColumn get localPath => text()();
  TextColumn get thumbPath => text().nullable()();
  DateTimeColumn get exifTakenAt => dateTime().nullable()();
  BoolColumn get isOriginal => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}
