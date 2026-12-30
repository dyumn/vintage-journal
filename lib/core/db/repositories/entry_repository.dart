// ignore_for_file: annotate_overrides
import 'package:drift/drift.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/entry_search_index.dart';
import 'package:vintage_journal/core/db/repositories/journal_stores.dart';

/// Entries plus their attached rows (comments, media, tags). Active entries
/// have `deletedAt == null`; the Recycle Bin lists the rest.
class EntryRepository implements EntryStore {
  EntryRepository(this._db);

  final AppDatabase _db;

  // -- Reading ---------------------------------------------------------------

  /// Active entries, newest entry date first.
  Stream<List<Entry>> watchActive({int? notebookId}) {
    final query = _db.select(_db.entries)
      ..where((t) {
        final active = t.deletedAt.isNull();
        return notebookId == null
            ? active
            : active & t.notebookId.equals(notebookId);
      })
      ..orderBy([
        (t) => OrderingTerm.desc(t.entryDate),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    return query.watch();
  }

  /// Soft-deleted entries, most recently deleted first.
  Stream<List<Entry>> watchRecycleBin() {
    final query = _db.select(_db.entries)
      ..where((t) => t.deletedAt.isNotNull())
      ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]);
    return query.watch();
  }

  Stream<Entry?> watchEntry(int id) {
    return (_db.select(_db.entries)..where((t) => t.id.equals(id)))
        .watchSingleOrNull();
  }

  Future<Entry?> getById(int id) {
    return (_db.select(_db.entries)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Full-text search over title + body (FTS5), active entries only, best
  /// match first. Re-emits when entries change.
  Stream<List<Entry>> search(String rawQuery) async* {
    final query = entrySearchQuery(rawQuery);
    if (query.isEmpty) {
      yield const [];
      return;
    }
    final index = entrySearchIndexTable;
    final matches = _db
        .customSelect(
          'SELECT rowid AS id FROM $index WHERE $index MATCH ? ORDER BY rank',
          variables: [Variable.withString(query)],
          readsFrom: {_db.entries},
        )
        .watch()
        .map((rows) => [for (final row in rows) row.read<int>('id')]);

    await for (final ids in matches) {
      final found = await (_db.select(_db.entries)
            ..where((t) => t.id.isIn(ids) & t.deletedAt.isNull()))
          .get();
      final byId = {for (final entry in found) entry.id: entry};
      yield [for (final id in ids) ?byId[id]];
    }
  }

  // -- Writing ---------------------------------------------------------------

  Future<int> insert(EntriesCompanion entry) =>
      _db.into(_db.entries).insert(entry);

  Future<void> replace(Entry entry) {
    return _db
        .update(_db.entries)
        .replace(entry.copyWith(updatedAt: DateTime.now()));
  }

  Future<void> setFavorite(int id, {required bool value}) =>
      _write(id, EntriesCompanion(isFavorite: Value(value)));

  Future<void> moveToRecycleBin(int id) =>
      _write(id, EntriesCompanion(deletedAt: Value(DateTime.now())));

  Future<void> restoreFromRecycleBin(int id) =>
      _write(id, const EntriesCompanion(deletedAt: Value(null)));

  /// Permanently deletes an entry and everything attached to it.
  Future<void> purge(int id) => _db.transaction(() async {
    await _deleteAttached(id);
    await (_db.delete(_db.entries)..where((t) => t.id.equals(id))).go();
  });

  Future<void> emptyRecycleBin() => _db.transaction(() async {
    final trashed = await (_db.selectOnly(_db.entries)
          ..addColumns([_db.entries.id])
          ..where(_db.entries.deletedAt.isNotNull()))
        .get();
    for (final row in trashed) {
      await _deleteAttached(row.read(_db.entries.id)!);
    }
    await (_db.delete(_db.entries)..where((t) => t.deletedAt.isNotNull()))
        .go();
  });

  Future<void> _write(int id, EntriesCompanion changes) {
    return (_db.update(_db.entries)..where((t) => t.id.equals(id))).write(
      changes.copyWith(updatedAt: Value(DateTime.now())),
    );
  }

  Future<void> _deleteAttached(int entryId) async {
    await (_db.delete(_db.entryComments)
          ..where((t) => t.entryId.equals(entryId)))
        .go();
    await (_db.delete(_db.entryMedia)
          ..where((t) => t.entryId.equals(entryId)))
        .go();
    await (_db.delete(_db.entryTags)
          ..where((t) => t.entryId.equals(entryId)))
        .go();
  }

  // -- Comments, media, tags -------------------------------------------------

  Future<int> addComment(int entryId, String body) {
    return _db.into(_db.entryComments).insert(
      EntryCommentsCompanion.insert(entryId: entryId, body: body),
    );
  }

  Stream<List<EntryComment>> watchComments(int entryId) {
    final query = _db.select(_db.entryComments)
      ..where((t) => t.entryId.equals(entryId))
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);
    return query.watch();
  }

  Future<void> deleteComment(int id) {
    return (_db.delete(_db.entryComments)..where((t) => t.id.equals(id))).go();
  }

  Future<int> addMedia(EntryMediaCompanion media) =>
      _db.into(_db.entryMedia).insert(media);

  Stream<List<EntryMediaItem>> watchMedia(int entryId) =>
      _mediaQuery(entryId).watch();

  /// Media attached to [entryId] in sort order (one-shot read).
  Future<List<EntryMediaItem>> getMedia(int entryId) =>
      _mediaQuery(entryId).get();

  SimpleSelectStatement<$EntryMediaTable, EntryMediaItem> _mediaQuery(int entryId) {
    return _db.select(_db.entryMedia)
      ..where((t) => t.entryId.equals(entryId))
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
  }

  Future<void> removeMedia(int id) {
    return (_db.delete(_db.entryMedia)..where((t) => t.id.equals(id))).go();
  }

  /// Tags attached to [entryId], by name.
  Stream<List<Tag>> watchTags(int entryId) =>
      _tagsQuery(entryId).watch().map((rows) => [for (final r in rows) r.readTable(_db.tags)]);

  /// Tags attached to [entryId], by name (one-shot read).
  Future<List<Tag>> getTags(int entryId) async {
    final rows = await _tagsQuery(entryId).get();
    return [for (final r in rows) r.readTable(_db.tags)];
  }

  JoinedSelectStatement<HasResultSet, dynamic> _tagsQuery(int entryId) {
    return _db.select(_db.tags).join([
      innerJoin(_db.entryTags, _db.entryTags.tagId.equalsExp(_db.tags.id)),
    ])
      ..where(_db.entryTags.entryId.equals(entryId))
      ..orderBy([OrderingTerm.asc(_db.tags.name)]);
  }

  /// Replaces the tag set of [entryId] with [tagIds].
  Future<void> setTags(int entryId, Set<int> tagIds) => _db.transaction(() async {
    await (_db.delete(_db.entryTags)
          ..where((t) => t.entryId.equals(entryId)))
        .go();
    if (tagIds.isEmpty) return;
    await _db.batch(
      (batch) => batch.insertAll(_db.entryTags, [
        for (final tagId in tagIds)
          EntryTagsCompanion.insert(entryId: entryId, tagId: tagId),
      ]),
    );
  });
}
