import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart' show Brightness;
import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/repositories/mood_repository.dart';
import 'package:vintage_journal/core/db/repositories/notebook_repository.dart';
import 'package:vintage_journal/core/db/repositories/settings_repository.dart';
import 'package:vintage_journal/core/db/repositories/tag_repository.dart';
import 'package:vintage_journal/core/db/repositories/template_repository.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';
import 'package:vintage_journal/core/theme/theme_settings.dart';

import 'test_support.dart';

void main() {
  late AppDatabase db;

  setUp(() async => db = openTestDatabase());
  tearDown(() => db.close());

  test('notebooks keep display order; deleting one unassigns its entries',
      () async {
    final notebooks = NotebookRepository(db);
    final entries = await seededEntryRepository(db);
    final second = await notebooks.insert(
      NotebooksCompanion.insert(name: 'Small adventures', sortOrder: const Value(-1)),
    );
    final entryId = await entries.insert(testEntry(notebookId: second));

    expect((await notebooks.watchAll().first).map((n) => n.id), [second, 1]);

    await notebooks.replace(
      (await notebooks.getById(second))!.copyWith(name: 'Big adventures'),
    );
    expect((await notebooks.getById(second))!.name, 'Big adventures');

    await notebooks.delete(second);
    expect(await notebooks.getById(second), isNull);
    expect((await entries.getById(entryId))!.notebookId, isNull);
  });

  test('moods: insert, replace, reorder; deleting one clears its entries',
      () async {
    final moods = MoodRepository(db);
    final entries = await seededEntryRepository(db);
    final calm = await moods.insert(MoodsCompanion.insert(
      label: 'Calm',
      colorHex: const Value('#CFE8E4'),
      scoreValue: const Value(90),
      sortOrder: const Value(99),
    ));
    final entryId = await entries.insert(testEntry(moodId: calm));
    expect((await moods.watchAll().first).last.id, calm);

    Future<Mood> read(int id) async =>
        (await db.select(db.moods).get()).firstWhere((m) => m.id == id);

    await moods.replace((await read(calm)).copyWith(label: 'Serene', scoreValue: 95));
    expect((await read(calm)).label, 'Serene');
    expect((await read(calm)).scoreValue, 95);

    final order = [calm, 8, 7, 6, 5, 4, 3, 2, 1];
    await moods.reorder(order);
    expect((await moods.watchAll().first).map((m) => m.id).toList(), order);

    await moods.delete(calm);
    expect((await db.select(db.moods).get()).map((m) => m.id), isNot(contains(calm)));
    expect((await entries.getById(entryId))!.moodId, isNull);
  });

  test('tags: delete removes links; watchEntryIds tracks usage', () async {
    final tags = TagRepository(db);
    final entries = await seededEntryRepository(db);
    final family = await tags.insert(TagsCompanion.insert(name: 'family'));
    final trip = await tags.insert(TagsCompanion.insert(name: 'trip'));
    final a = await entries.insert(testEntry());
    final b = await entries.insert(testEntry(date: DateTime(2026, 12, 26)));
    await entries.setTags(a, {family, trip});
    await entries.setTags(b, {family});

    expect((await tags.watchAll().first).map((t) => t.name), ['family', 'trip']);
    expect(await tags.watchEntryIds(family).first, {a, b});
    expect(await tags.watchEntryIds(trip).first, {a});

    await tags.delete(family);
    expect(await tags.watchEntryIds(family).first, isEmpty);
    expect(await db.select(db.entryTags).get(), hasLength(1));
  });

  test('templates: built-in, custom and inspiration streams', () async {
    final templates = TemplateRepository(db);
    expect(await templates.watchBuiltIn().first, isEmpty);

    await seededEntryRepository(db);
    expect((await templates.watchBuiltIn().first).map((t) => t.name), hasLength(4));
    expect((await templates.watchInspiration().first).map((t) => t.name),
        ['Study', 'Work', 'Life', 'Emotions', 'Sports']);
    expect(await templates.watchCustom().first, isEmpty);

    final id = await templates.insert(TemplatesCompanion.insert(
      name: 'Morning pages', description: const Value('Three pages, longhand.'),
    ));
    final custom = await templates.watchCustom().first;
    expect(custom.map((t) => t.id), [id]);
    expect(custom.single.isBuiltIn, isFalse);

    await templates.delete(id);
    expect(await templates.watchCustom().first, isEmpty);
    expect(await templates.watchInspiration().first, hasLength(5),
        reason: 'built-ins are untouched');
  });

  test('settings: raw key/JSON store and theme round-trip', () async {
    final settings = SettingsRepository(db);
    expect(await settings.read('timeline.style'), isNull);
    expect(await settings.watch('timeline.style').first, isNull);

    await settings.write('timeline.style', '{"layout":"axis"}');
    expect(await settings.read('timeline.style'), '{"layout":"axis"}');
    await settings.write('timeline.style', '{"layout":"classic"}');
    expect(await settings.read('timeline.style'), '{"layout":"classic"}',
        reason: 'write upserts');
    expect(await db.select(db.appSettings).get(), hasLength(1));

    expect(await settings.readThemeSettings(), isNull);
    const dark = ThemeSettings(
      brightness: Brightness.dark, fontPreset: FontPreset.warmBookshop,
    );
    await settings.writeThemeSettings(dark);
    final loaded = await settings.readThemeSettings();
    expect(loaded!.brightness, Brightness.dark);
    expect(loaded.fontPreset, FontPreset.warmBookshop);
    final watched = await settings.watchThemeSettings().first;
    expect(watched!.brightness, Brightness.dark);
    expect(watched.fontPreset, FontPreset.warmBookshop);

    await settings.remove(SettingsRepository.themeSettingsKey);
    expect(await settings.readThemeSettings(), isNull);
  });
}
