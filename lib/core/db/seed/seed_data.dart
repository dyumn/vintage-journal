import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/seed/seed_inspiration.dart';
import 'package:vintage_journal/core/db/seed/seed_moods.dart';
import 'package:vintage_journal/core/db/seed/seed_templates.dart';

/// The first notebook on the Shelf: a five-year diary.
NotebooksCompanion get defaultNotebook => NotebooksCompanion.insert(
  id: const Value(1),
  name: 'Ordinary wonders',
  coverStyleJson: Value(jsonEncode({'cloth': 'slate'})),
  pageStyleJson: Value(jsonEncode({'paper': 'natural_white'})),
  yearRange: const Value('2026 — 2030'),
);

/// Fills the tables that are still empty with the plan's first-launch data:
/// 1 notebook, 8 moods, 4 built-in templates, 5 Inspiration categories.
/// Idempotent, and never overwrites data the user already has.
Future<void> seedDatabase(AppDatabase db) => db.transaction(() async {
  if (await _isEmpty(db.select(db.notebooks))) {
    await db.into(db.notebooks).insert(defaultNotebook);
  }
  if (await _isEmpty(db.select(db.moods))) {
    await _insertAll(db, db.moods, [
      for (var i = 0; i < seedMoods.length; i++)
        MoodsCompanion.insert(
          id: Value(seedMoods[i].id),
          label: seedMoods[i].label,
          iconKey: Value(seedMoods[i].iconKey),
          colorHex: Value(seedMoods[i].colorHex),
          scoreValue: Value(seedMoods[i].score),
          sortOrder: Value(i),
          isDefault: const Value(true),
        ),
    ]);
  }
  if (await _isEmpty(db.select(db.templates))) {
    await _insertAll(db, db.templates, [
      for (final t in builtInTemplates)
        TemplatesCompanion.insert(
          id: Value(t.id),
          name: t.name,
          description: Value(t.description),
          category: Value(t.category),
          contentDeltaJson: Value(quillDelta(t.lines)),
          isBuiltIn: const Value(true),
        ),
      for (final c in inspirationCategories)
        TemplatesCompanion.insert(
          id: Value(c.id),
          name: c.category,
          description: const Value('Inspiration prompts'),
          category: const Value(inspirationCategory),
          contentDeltaJson: Value(promptsJson(c.prompts)),
          isBuiltIn: const Value(true),
        ),
    ]);
  }
});

Future<void> _insertAll<T extends Table, D>(
  AppDatabase db,
  TableInfo<T, D> table,
  List<Insertable<D>> rows,
) {
  return db.batch((batch) => batch.insertAll(table, rows));
}

Future<bool> _isEmpty(SimpleSelectStatement statement) async =>
    (await statement.get()).isEmpty;
