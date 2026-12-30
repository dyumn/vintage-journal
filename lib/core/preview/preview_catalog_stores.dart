import 'package:drift/drift.dart' show Value;
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/repositories/journal_stores.dart';
import 'package:vintage_journal/core/db/repositories/settings_repository.dart';
import 'package:vintage_journal/core/preview/preview_state.dart';
import 'package:vintage_journal/core/theme/theme_settings.dart';

/// In-memory notebook store for the web preview build.
class PreviewNotebookStore implements NotebookStore {
  PreviewNotebookStore(this._state);

  final PreviewState _state;

  @override
  Stream<List<Notebook>> watchAll() => _state.watch(_all);

  List<Notebook> _all() {
    final rows = [..._state.notebooks]
      ..sort((a, b) {
        final byOrder = a.sortOrder.compareTo(b.sortOrder);
        return byOrder != 0 ? byOrder : a.createdAt.compareTo(b.createdAt);
      });
    return rows;
  }

  @override
  Future<Notebook?> getById(int id) async {
    for (final notebook in _state.notebooks) {
      if (notebook.id == id) return notebook;
    }
    return null;
  }

  @override
  Future<int> insert(NotebooksCompanion notebook) async {
    final id = notebook.id.present ? notebook.id.value : _state.nextNotebookId++;
    final row = Notebook(
      id: id,
      name: notebook.name.present ? notebook.name.value : 'Notebook',
      coverStyleJson: notebook.coverStyleJson.present ? notebook.coverStyleJson.value : null,
      pageStyleJson: notebook.pageStyleJson.present ? notebook.pageStyleJson.value : null,
      yearRange: notebook.yearRange.present ? notebook.yearRange.value : '',
      sortOrder: notebook.sortOrder.present ? notebook.sortOrder.value : 0,
      createdAt: notebook.createdAt.present ? notebook.createdAt.value : DateTime.now(),
    );
    _state.notebooks.add(row);
    _state.notify();
    return id;
  }

  @override
  Future<void> replace(Notebook notebook) async {
    final index = _state.notebooks.indexWhere((n) => n.id == notebook.id);
    if (index >= 0) _state.notebooks[index] = notebook;
    _state.notify();
  }

  @override
  Future<void> delete(int id) async {
    _state.notebooks.removeWhere((n) => n.id == id);
    for (var i = 0; i < _state.entries.length; i++) {
      if (_state.entries[i].notebookId == id) {
        _state.entries[i] = _state.entries[i].copyWith(notebookId: const Value(null));
      }
    }
    _state.notify();
  }
}

/// In-memory mood store for the web preview build.
class PreviewMoodStore implements MoodStore {
  PreviewMoodStore(this._state);

  final PreviewState _state;

  @override
  Stream<List<Mood>> watchAll() => _state.watch(_all);

  List<Mood> _all() {
    final rows = [..._state.moods]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return rows;
  }

  @override
  Future<int> insert(MoodsCompanion mood) async {
    final id = mood.id.present ? mood.id.value : _state.nextMoodId++;
    final row = Mood(
      id: id,
      label: mood.label.present ? mood.label.value : 'Mood',
      iconKey: mood.iconKey.present ? mood.iconKey.value : '',
      colorHex: mood.colorHex.present ? mood.colorHex.value : '#CCCCCC',
      scoreValue: mood.scoreValue.present ? mood.scoreValue.value : 50,
      sortOrder: mood.sortOrder.present ? mood.sortOrder.value : _state.moods.length,
      isDefault: mood.isDefault.present ? mood.isDefault.value : false,
    );
    _state.moods.add(row);
    _state.notify();
    return id;
  }

  @override
  Future<void> replace(Mood mood) async {
    final index = _state.moods.indexWhere((m) => m.id == mood.id);
    if (index >= 0) _state.moods[index] = mood;
    _state.notify();
  }

  @override
  Future<void> delete(int id) async {
    _state.moods.removeWhere((m) => m.id == id);
    for (var i = 0; i < _state.entries.length; i++) {
      if (_state.entries[i].moodId == id) {
        _state.entries[i] = _state.entries[i].copyWith(moodId: const Value(null));
      }
    }
    _state.notify();
  }

  @override
  Future<void> reorder(List<int> orderedIds) async {
    for (var i = 0; i < orderedIds.length; i++) {
      final index = _state.moods.indexWhere((m) => m.id == orderedIds[i]);
      if (index >= 0) _state.moods[index] = _state.moods[index].copyWith(sortOrder: i);
    }
    _state.notify();
  }
}

/// In-memory tag store for the web preview build.
class PreviewTagStore implements TagStore {
  PreviewTagStore(this._state);

  final PreviewState _state;

  @override
  Stream<List<Tag>> watchAll() => _state.watch(_all);

  List<Tag> _all() => [..._state.tags]..sort((a, b) => a.name.compareTo(b.name));

  @override
  Future<List<Tag>> getAll() async => _all();

  @override
  Stream<Set<int>> watchEntryIds(int tagId) {
    return _state.watch(() => {
      for (final entry in _state.entryTags.entries)
        if (entry.value.contains(tagId)) entry.key,
    });
  }

  @override
  Future<int> insert(TagsCompanion tag) async {
    final id = tag.id.present ? tag.id.value : _state.nextTagId++;
    final row = Tag(
      id: id,
      name: tag.name.present ? tag.name.value : 'tag',
      colorHex: tag.colorHex.present ? tag.colorHex.value : null,
    );
    _state.tags.add(row);
    _state.notify();
    return id;
  }

  @override
  Future<void> replace(Tag tag) async {
    final index = _state.tags.indexWhere((t) => t.id == tag.id);
    if (index >= 0) _state.tags[index] = tag;
    _state.notify();
  }

  @override
  Future<void> delete(int id) async {
    _state.tags.removeWhere((t) => t.id == id);
    for (final ids in _state.entryTags.values) {
      ids.remove(id);
    }
    _state.notify();
  }
}

/// In-memory template / inspiration store for the web preview build.
class PreviewTemplateStore implements TemplateStore {
  PreviewTemplateStore(this._state);

  final PreviewState _state;

  @override
  Stream<List<Template>> watchBuiltIn() => _state.watch(
    () => _where((t) => t.isBuiltIn && t.category != inspirationCategory),
  );

  @override
  Stream<List<Template>> watchCustom() =>
      _state.watch(() => _where((t) => !t.isBuiltIn));

  @override
  Stream<List<Template>> watchInspiration() => _state.watch(
    () => _where((t) => t.category == inspirationCategory),
  );

  @override
  Future<List<Template>> getInspiration() async =>
      _where((t) => t.category == inspirationCategory);

  @override
  Future<List<Template>> getVisibleTemplates() async {
    final rows = _where((t) => t.category != inspirationCategory);
    return [
      ...rows.where((t) => !t.isBuiltIn),
      ...rows.where((t) => t.isBuiltIn),
    ];
  }

  List<Template> _where(bool Function(Template) test) {
    return _state.templates.where(test).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
  }

  @override
  Future<int> insert(TemplatesCompanion template) async {
    final id = template.id.present ? template.id.value : _state.nextTemplateId++;
    final row = Template(
      id: id,
      name: template.name.present ? template.name.value : 'Template',
      description: template.description.present ? template.description.value : '',
      category: template.category.present ? template.category.value : '',
      contentDeltaJson: template.contentDeltaJson.present
          ? template.contentDeltaJson.value
          : null,
      isBuiltIn: template.isBuiltIn.present ? template.isBuiltIn.value : false,
    );
    _state.templates.add(row);
    _state.notify();
    return id;
  }

  @override
  Future<void> replace(Template template) async {
    final index = _state.templates.indexWhere((t) => t.id == template.id);
    if (index >= 0) _state.templates[index] = template;
    _state.notify();
  }

  @override
  Future<void> delete(int id) async {
    _state.templates.removeWhere((t) => t.id == id);
    _state.notify();
  }
}

/// In-memory settings store for the web preview build.
class PreviewSettingsStore implements SettingsStore {
  PreviewSettingsStore(this._state);

  final PreviewState _state;

  @override
  Future<String?> read(String key) async => _state.settings[key];

  @override
  Future<void> write(String key, String valueJson) async {
    _state.settings[key] = valueJson;
    _state.notify();
  }

  @override
  Future<void> remove(String key) async {
    _state.settings.remove(key);
    _state.notify();
  }

  @override
  Stream<String?> watch(String key) {
    return _state.watch(() => _state.settings[key]);
  }

  @override
  Future<ThemeSettings?> readThemeSettings() async =>
      SettingsRepository.decodeThemeSettings(_state.settings[SettingsRepository.themeSettingsKey]);

  @override
  Future<void> writeThemeSettings(ThemeSettings settings) {
    return write(SettingsRepository.themeSettingsKey, SettingsRepository.encodeThemeSettings(settings));
  }

  @override
  Stream<ThemeSettings?> watchThemeSettings() {
    return watch(SettingsRepository.themeSettingsKey).map(SettingsRepository.decodeThemeSettings);
  }
}
