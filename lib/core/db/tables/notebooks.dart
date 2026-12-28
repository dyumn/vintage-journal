import 'package:drift/drift.dart';

/// Plan §4 `notebooks`: Shelf notebooks plus their cover/page builder
/// settings (`cover_style_json`, `page_style_json`).
class Notebooks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get coverStyleJson => text().nullable()();
  TextColumn get pageStyleJson => text().nullable()();
  TextColumn get yearRange => text().withDefault(const Constant(''))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
