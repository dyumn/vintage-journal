// ignore_for_file: annotate_overrides
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/repositories/journal_stores.dart';

/// Diary templates (built-in + custom) and Inspiration prompt categories.
class TemplateRepository implements TemplateStore {
  TemplateRepository(this._db);

  final AppDatabase _db;

  Stream<List<Template>> watchBuiltIn() => _where(
    (t) => t.isBuiltIn.equals(true) & t.category.isNotValue(inspirationCategory),
  );
  Stream<List<Template>> watchCustom() =>
      _where((t) => t.isBuiltIn.equals(false));
  Stream<List<Template>> watchInspiration() => _where((t) => t.category.equals(inspirationCategory));

  /// Inspiration prompt categories in id order (one-shot read).
  Future<List<Template>> getInspiration() => (_db.select(_db.templates)
        ..where((t) => t.category.equals(inspirationCategory))
        ..orderBy([(t) => OrderingTerm.asc(t.id)]))
      .get();

  /// Custom templates followed by built-in templates (one-shot read,
  /// excluding Inspiration categories).
  Future<List<Template>> getVisibleTemplates() async {
    final rows = await (_db.select(_db.templates)
          ..where((t) => t.category.isNotValue(inspirationCategory))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    return [
      ...rows.where((t) => !t.isBuiltIn),
      ...rows.where((t) => t.isBuiltIn),
    ];
  }

  Stream<List<Template>> _where(Expression<bool> Function($TemplatesTable t) predicate) {
    final query = _db.select(_db.templates)..where(predicate)..orderBy([(t) => OrderingTerm.asc(t.id)]);
    return query.watch();
  }

  /// Prompt list stored in an Inspiration category row.
  static List<String> promptsOf(Template category) {
    final json = jsonDecode(category.contentDeltaJson ?? '{}') as Map<String, dynamic>;
    return [for (final p in json['prompts'] as List? ?? const []) p as String];
  }

  Future<int> insert(TemplatesCompanion template) => _db.into(_db.templates).insert(template);

  Future<void> replace(Template template) => _db.update(_db.templates).replace(template);

  Future<void> delete(int id) => (_db.delete(_db.templates)..where((t) => t.id.equals(id))).go();
}
