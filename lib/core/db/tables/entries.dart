import 'package:drift/drift.dart';
import 'package:vintage_journal/core/db/converters.dart';
import 'package:vintage_journal/core/db/tables/moods.dart';
import 'package:vintage_journal/core/db/tables/notebooks.dart';

/// Plan §4 `entries`. `deletedAt` powers the Recycle Bin; `bodyPlain` feeds
/// the FTS5 index.
@DataClassName('Entry')
class Entries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get notebookId => integer().nullable().references(Notebooks, #id)();
  TextColumn get entryDate => text().map(const DateConverter())();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get bodyDeltaJson => text().nullable()();
  TextColumn get bodyPlain => text().withDefault(const Constant(''))();
  IntColumn get moodId => integer().nullable().references(Moods, #id)();
  TextColumn get weatherCode => text().nullable()();
  TextColumn get locationText => text().nullable()();
  TextColumn get paperTheme => text().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();
}
