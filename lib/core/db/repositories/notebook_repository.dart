// ignore_for_file: annotate_overrides
import 'package:drift/drift.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/repositories/journal_stores.dart';

/// The Shelf: notebooks in display order.
class NotebookRepository implements NotebookStore {
  NotebookRepository(this._db);

  final AppDatabase _db;

  Stream<List<Notebook>> watchAll() {
    final query = _db.select(_db.notebooks)
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.createdAt),
      ]);
    return query.watch();
  }

  Future<Notebook?> getById(int id) {
    return (_db.select(_db.notebooks)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insert(NotebooksCompanion notebook) =>
      _db.into(_db.notebooks).insert(notebook);

  Future<void> replace(Notebook notebook) =>
      _db.update(_db.notebooks).replace(notebook);

  /// Deletes a notebook. Its entries are kept and become unassigned
  /// (`notebookId == null`) rather than being deleted with it.
  Future<void> delete(int id) => _db.transaction(() async {
    await (_db.update(_db.entries)..where((t) => t.notebookId.equals(id)))
        .write(const EntriesCompanion(notebookId: Value(null)));
    await (_db.delete(_db.notebooks)..where((t) => t.id.equals(id))).go();
  });
}
