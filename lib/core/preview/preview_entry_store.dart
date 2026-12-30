import 'package:drift/drift.dart' show Value;
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/repositories/journal_stores.dart';
import 'package:vintage_journal/core/preview/preview_state.dart';

/// In-memory [EntryStore] used by the web preview build.
class PreviewEntryStore implements EntryStore {
  PreviewEntryStore(this._state);

  final PreviewState _state;

  @override
  Stream<List<Entry>> watchActive({int? notebookId}) {
    return _state.watch(() {
      final rows = _state.entries.where((e) {
        if (e.deletedAt != null) return false;
        return notebookId == null || e.notebookId == notebookId;
      }).toList();
      rows.sort(_byDateDesc);
      return rows;
    });
  }

  @override
  Stream<List<Entry>> watchRecycleBin() {
    return _state.watch(() {
      final rows = _state.entries.where((e) => e.deletedAt != null).toList();
      rows.sort((a, b) => b.deletedAt!.compareTo(a.deletedAt!));
      return rows;
    });
  }

  @override
  Stream<Entry?> watchEntry(int id) {
    return _state.watch(() => _find(id));
  }

  @override
  Future<Entry?> getById(int id) async => _find(id);

  @override
  Stream<List<Entry>> search(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return Stream.value(const []);
    return _state.watch(() {
      final rows = _state.entries
          .where(
            (e) =>
                e.deletedAt == null &&
                (e.title.toLowerCase().contains(query) ||
                    e.bodyPlain.toLowerCase().contains(query)),
          )
          .toList()
        ..sort(_byDateDesc);
      return rows;
    });
  }

  @override
  Future<int> insert(EntriesCompanion entry) async {
    final now = DateTime.now();
    final id = entry.id.present ? entry.id.value : _state.nextEntryId++;
    final row = Entry(
      id: id,
      notebookId: entry.notebookId.present ? entry.notebookId.value : null,
      entryDate: entry.entryDate.present ? entry.entryDate.value : now,
      title: entry.title.present ? entry.title.value : '',
      bodyDeltaJson: entry.bodyDeltaJson.present ? entry.bodyDeltaJson.value : null,
      bodyPlain: entry.bodyPlain.present ? entry.bodyPlain.value : '',
      moodId: entry.moodId.present ? entry.moodId.value : null,
      weatherCode: entry.weatherCode.present ? entry.weatherCode.value : null,
      locationText: entry.locationText.present ? entry.locationText.value : null,
      paperTheme: entry.paperTheme.present ? entry.paperTheme.value : null,
      isFavorite: entry.isFavorite.present ? entry.isFavorite.value : false,
      createdAt: entry.createdAt.present ? entry.createdAt.value : now,
      updatedAt: entry.updatedAt.present ? entry.updatedAt.value : now,
      deletedAt: entry.deletedAt.present ? entry.deletedAt.value : null,
    );
    _state.entries.add(row);
    _state.notify();
    return id;
  }

  @override
  Future<void> replace(Entry entry) async {
    final index = _state.entries.indexWhere((e) => e.id == entry.id);
    if (index < 0) return;
    _state.entries[index] = entry.copyWith(updatedAt: DateTime.now());
    _state.notify();
  }

  @override
  Future<void> setFavorite(int id, {required bool value}) async {
    _update(id, (e) => e.copyWith(isFavorite: value, updatedAt: DateTime.now()));
  }

  @override
  Future<void> moveToRecycleBin(int id) async {
    _update(id, (e) => e.copyWith(deletedAt: Value(DateTime.now()), updatedAt: DateTime.now()));
  }

  @override
  Future<void> restoreFromRecycleBin(int id) async {
    _update(id, (e) => e.copyWith(deletedAt: const Value(null), updatedAt: DateTime.now()));
  }

  @override
  Future<void> purge(int id) async {
    _state.entries.removeWhere((e) => e.id == id);
    _removeAttached(id);
    _state.notify();
  }

  @override
  Future<void> emptyRecycleBin() async {
    final trashed = _state.entries.where((e) => e.deletedAt != null).map((e) => e.id).toList();
    for (final id in trashed) {
      _removeAttached(id);
    }
    _state.entries.removeWhere((e) => e.deletedAt != null);
    _state.notify();
  }

  @override
  Future<int> addComment(int entryId, String body) async {
    final comment = EntryComment(
      id: _state.nextCommentId++,
      entryId: entryId,
      body: body,
      createdAt: DateTime.now(),
    );
    _state.comments.add(comment);
    _state.notify();
    return comment.id;
  }

  @override
  Stream<List<EntryComment>> watchComments(int entryId) {
    return _state.watch(() {
      final rows = _state.comments.where((c) => c.entryId == entryId).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return rows;
    });
  }

  @override
  Future<void> deleteComment(int id) async {
    _state.comments.removeWhere((c) => c.id == id);
    _state.notify();
  }

  @override
  Future<int> addMedia(EntryMediaCompanion media) async {
    final row = EntryMediaItem(
      id: media.id.present ? media.id.value : _state.nextMediaId++,
      entryId: media.entryId.present ? media.entryId.value : 0,
      type: media.type.present ? media.type.value : 'photo',
      localPath: media.localPath.present ? media.localPath.value : '',
      thumbPath: media.thumbPath.present ? media.thumbPath.value : null,
      exifTakenAt: media.exifTakenAt.present ? media.exifTakenAt.value : null,
      isOriginal: media.isOriginal.present ? media.isOriginal.value : true,
      sortOrder: media.sortOrder.present ? media.sortOrder.value : 0,
    );
    _state.media.add(row);
    _state.notify();
    return row.id;
  }

  @override
  Stream<List<EntryMediaItem>> watchMedia(int entryId) {
    return _state.watch(() => _mediaFor(entryId));
  }

  @override
  Future<List<EntryMediaItem>> getMedia(int entryId) async => _mediaFor(entryId);

  @override
  Future<void> removeMedia(int id) async {
    _state.media.removeWhere((m) => m.id == id);
    _state.notify();
  }

  @override
  Stream<List<Tag>> watchTags(int entryId) {
    return _state.watch(() => _tagsFor(entryId));
  }

  @override
  Future<List<Tag>> getTags(int entryId) async => _tagsFor(entryId);

  @override
  Future<void> setTags(int entryId, Set<int> tagIds) async {
    if (tagIds.isEmpty) {
      _state.entryTags.remove(entryId);
    } else {
      _state.entryTags[entryId] = {...tagIds};
    }
    _state.notify();
  }

  Entry? _find(int id) {
    for (final entry in _state.entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  void _update(int id, Entry Function(Entry) change) {
    final index = _state.entries.indexWhere((e) => e.id == id);
    if (index < 0) return;
    _state.entries[index] = change(_state.entries[index]);
    _state.notify();
  }

  void _removeAttached(int id) {
    _state.comments.removeWhere((c) => c.entryId == id);
    _state.media.removeWhere((m) => m.entryId == id);
    _state.entryTags.remove(id);
  }

  List<EntryMediaItem> _mediaFor(int entryId) {
    final rows = _state.media.where((m) => m.entryId == entryId).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return rows;
  }

  List<Tag> _tagsFor(int entryId) {
    final ids = _state.entryTags[entryId] ?? const <int>{};
    final rows = _state.tags.where((t) => ids.contains(t.id)).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return rows;
  }

  static int _byDateDesc(Entry a, Entry b) {
    final byDate = b.entryDate.compareTo(a.entryDate);
    return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
  }
}
