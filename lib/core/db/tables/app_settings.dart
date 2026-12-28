import 'package:drift/drift.dart';

/// Plan §4 `app_settings`: key / JSON value store for every Timeline Style,
/// Diary Page Style, Theme, Font, Lock and Common setting.
@DataClassName('AppSetting')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get valueJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {key};
}
