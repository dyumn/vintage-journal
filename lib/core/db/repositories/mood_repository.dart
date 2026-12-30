// ignore_for_file: annotate_overrides
import 'package:drift/drift.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/repositories/journal_stores.dart';

/// Moods for the mood selector, calendar and Mood Score graph.
class MoodRepository implements MoodStore {
  MoodRepository(this._db);

  final AppDatabase _db;

  Stream<List<Mood>> watchAll() {
    final query = _db.select(_db.moods)
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
    return query.watch();
  }

  Future<int> insert(MoodsCompanion mood) => _db.into(_db.moods).insert(mood);

  Future<void> replace(Mood mood) => _db.update(_db.moods).replace(mood);

  /// Deletes a mood; entries that used it become mood-less.
  Future<void> delete(int id) => _db.transaction(() async {
    await (_db.update(_db.entries)..where((t) => t.moodId.equals(id)))
        .write(const EntriesCompanion(moodId: Value(null)));
    await (_db.delete(_db.moods)..where((t) => t.id.equals(id))).go();
  });

  /// Stores a new display order (drag-reorder).
  Future<void> reorder(List<int> orderedIds) => _db.transaction(() async {
    for (var i = 0; i < orderedIds.length; i++) {
      await (_db.update(_db.moods)..where((t) => t.id.equals(orderedIds[i])))
          .write(MoodsCompanion(sortOrder: Value(i)));
    }
  });
}
