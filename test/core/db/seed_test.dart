import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/repositories/template_repository.dart';
import 'package:vintage_journal/core/db/seed/seed_data.dart';

import 'test_support.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = openTestDatabase());
  tearDown(() => db.close());

  test('seeds 1 notebook, 8 default moods, 4 built-in templates and '
      '5 inspiration categories', () async {
    await seedDatabase(db);

    final notebooks = await db.select(db.notebooks).get();
    expect(notebooks.map((n) => n.name), ['Ordinary wonders']);
    expect(notebooks.single.yearRange, '2026 — 2030');

    final moods = await db.select(db.moods).get()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    expect(moods.map((m) => m.label), [
      'Joy', 'Satisfied', 'Not bad', 'So-so', 'Depressed', 'Sad', 'Unhappy', 'Angry',
    ]);
    expect(moods.map((m) => m.scoreValue), [100, 85, 70, 55, 40, 30, 20, 10]);
    expect(moods.every((m) => m.isDefault), isTrue);
    expect(moods.every((m) => m.colorHex.startsWith('#')), isTrue);

    final templates = await db.select(db.templates).get();
    final builtIn = templates
        .where((t) => t.isBuiltIn && t.category != inspirationCategory)
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    expect(builtIn.map((t) => t.name), [
      'Four-panel diary', '3-2-1 Journal', 'Three-line diary', 'Daily Log',
    ]);
    expect(builtIn.every((t) => t.contentDeltaJson!.contains('"ops"')), isTrue);

    final inspiration = templates
        .where((t) => t.category == inspirationCategory)
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    expect(inspiration.map((t) => t.name),
        ['Study', 'Work', 'Life', 'Emotions', 'Sports']);
    for (final category in inspiration) {
      final count = TemplateRepository.promptsOf(category).length;
      expect(count, greaterThanOrEqualTo(8), reason: category.name);
      expect(count, lessThanOrEqualTo(9), reason: category.name);
    }
  });

  test('seeding twice adds nothing', () async {
    await seedDatabase(db);
    await seedDatabase(db);
    expect(await db.select(db.notebooks).get(), hasLength(1));
    expect(await db.select(db.moods).get(), hasLength(8));
    expect(await db.select(db.templates).get(), hasLength(9));
  });

  test('a table the user already filled is left alone', () async {
    await db.into(db.moods).insert(MoodsCompanion.insert(label: 'Calm'));
    await seedDatabase(db);
    expect((await db.select(db.moods).get()).map((m) => m.label), ['Calm']);
    expect(await db.select(db.notebooks).get(), hasLength(1));
  });
}
