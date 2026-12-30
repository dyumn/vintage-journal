// ignore_for_file: annotate_overrides
import 'package:drift/drift.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/repositories/journal_stores.dart';

/// Tags and the entry <-> tag links.
class TagRepository implements TagStore {
  TagRepository(this._db);

  final AppDatabase _db;

  Stream<List<Tag>> watchAll() {
    final query = _db.select(_db.tags)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch();
  }

  /// All tags, by name (one-shot read).
  Future<List<Tag>> getAll() =>
      (_db.select(_db.tags)..orderBy([(t) => OrderingTerm.asc(t.name)])).get();

  /// Ids of entries (including trashed ones) carrying [tagId].
  Stream<Set<int>> watchEntryIds(int tagId) {
    final query = _db.selectOnly(_db.entryTags)
      ..addColumns([_db.entryTags.entryId])
      ..where(_db.entryTags.tagId.equals(tagId));
    return query.watch().map((rows) => {for (final r in rows) r.read(_db.entryTags.entryId)!});
  }

  Future<int> insert(TagsCompanion tag) => _db.into(_db.tags).insert(tag);

  Future<void> replace(Tag tag) => _db.update(_db.tags).replace(tag);

  /// Deletes a tag and all of its links.
  Future<void> delete(int id) => _db.transaction(() async {
    await (_db.delete(_db.entryTags)..where((t) => t.tagId.equals(id))).go();
    await (_db.delete(_db.tags)..where((t) => t.id.equals(id))).go();
  });
}
