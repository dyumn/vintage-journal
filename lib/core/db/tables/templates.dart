import 'package:drift/drift.dart';

/// Plan §4 `templates`: built-in and custom diary templates. Rows with
/// `category == inspirationCategory` hold the Inspiration prompt lists.
@DataClassName('Template')
class Templates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get category => text().withDefault(const Constant(''))();
  TextColumn get contentDeltaJson => text().nullable()();
  BoolColumn get isBuiltIn => boolean().withDefault(const Constant(false))();
}

/// Category value marking Inspiration prompt collections.
const String inspirationCategory = 'inspiration';
