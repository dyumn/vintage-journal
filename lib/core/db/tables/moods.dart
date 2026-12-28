import 'package:drift/drift.dart';

/// Plan §4 `moods`: the 8 defaults plus user-defined moods. `scoreValue`
/// (1-100) weights the Mood Score graph.
class Moods extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get label => text().unique()();
  TextColumn get iconKey => text().withDefault(const Constant(''))();
  TextColumn get colorHex => text().withDefault(const Constant('#CCCCCC'))();
  IntColumn get scoreValue => integer().withDefault(const Constant(50))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
}
