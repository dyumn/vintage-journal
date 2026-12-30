import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/theme/theme_settings.dart';

/// Storage contracts shared by the Drift repositories and the in-memory web
/// preview layer. Features depend on these, never on SQLite directly.

abstract interface class EntryStore {
  Stream<List<Entry>> watchActive({int? notebookId});
  Stream<List<Entry>> watchRecycleBin();
  Stream<Entry?> watchEntry(int id);
  Future<Entry?> getById(int id);
  Stream<List<Entry>> search(String rawQuery);
  Future<int> insert(EntriesCompanion entry);
  Future<void> replace(Entry entry);
  Future<void> setFavorite(int id, {required bool value});
  Future<void> moveToRecycleBin(int id);
  Future<void> restoreFromRecycleBin(int id);
  Future<void> purge(int id);
  Future<void> emptyRecycleBin();
  Future<int> addComment(int entryId, String body);
  Stream<List<EntryComment>> watchComments(int entryId);
  Future<void> deleteComment(int id);
  Future<int> addMedia(EntryMediaCompanion media);
  Stream<List<EntryMediaItem>> watchMedia(int entryId);
  Future<List<EntryMediaItem>> getMedia(int entryId);
  Future<void> removeMedia(int id);
  Stream<List<Tag>> watchTags(int entryId);
  Future<List<Tag>> getTags(int entryId);
  Future<void> setTags(int entryId, Set<int> tagIds);
}

abstract interface class NotebookStore {
  Stream<List<Notebook>> watchAll();
  Future<Notebook?> getById(int id);
  Future<int> insert(NotebooksCompanion notebook);
  Future<void> replace(Notebook notebook);
  Future<void> delete(int id);
}

abstract interface class MoodStore {
  Stream<List<Mood>> watchAll();
  Future<int> insert(MoodsCompanion mood);
  Future<void> replace(Mood mood);
  Future<void> delete(int id);
  Future<void> reorder(List<int> orderedIds);
}

abstract interface class TagStore {
  Stream<List<Tag>> watchAll();
  Future<List<Tag>> getAll();
  Stream<Set<int>> watchEntryIds(int tagId);
  Future<int> insert(TagsCompanion tag);
  Future<void> replace(Tag tag);
  Future<void> delete(int id);
}

abstract interface class TemplateStore {
  Stream<List<Template>> watchBuiltIn();
  Stream<List<Template>> watchCustom();
  Stream<List<Template>> watchInspiration();
  Future<List<Template>> getInspiration();
  Future<List<Template>> getVisibleTemplates();
  Future<int> insert(TemplatesCompanion template);
  Future<void> replace(Template template);
  Future<void> delete(int id);
}

abstract interface class SettingsStore {
  Future<String?> read(String key);
  Future<void> write(String key, String valueJson);
  Future<void> remove(String key);
  Stream<String?> watch(String key);
  Future<ThemeSettings?> readThemeSettings();
  Future<void> writeThemeSettings(ThemeSettings settings);
  Stream<ThemeSettings?> watchThemeSettings();
}
