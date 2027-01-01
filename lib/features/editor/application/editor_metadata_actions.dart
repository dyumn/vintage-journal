import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/database_providers.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/metadata_sheets.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/picker_layout.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/tags_sheet.dart';

/// Metadata strip pickers. Each returns the chosen value (null = cancelled),
/// so the editor state stays in one place.

Future<DateTime?> pickEntryDate(BuildContext context, DateTime current) {
  return showFramedDatePicker(
    context,
    initialDate: current,
    firstDate: DateTime(1900),
    lastDate: DateTime(2200),
  );
}

Future<String?> pickWeatherCode(BuildContext context, String? current) async {
  final w = await showWeatherSheet(context, current);
  return w?.code;
}

/// Returns the selected tag ids and a id → name map for the label.
Future<({Set<int> ids, Map<int, String> names})?> pickTags(
  WidgetRef ref,
  BuildContext context,
  Set<int> current,
) async {
  final ids = await showTagsSheet(context, selectedIds: current);
  if (ids == null) return null;
  final repo = await ref.read(tagRepositoryProvider.future);
  final all = await repo.getAll();
  return (ids: ids, names: {for (final t in all) t.id: t.name});
}

/// Returns the chosen notebook, or `none` to clear it.
Future<({Notebook? notebook, bool none})?> pickNotebook(
  WidgetRef ref,
  BuildContext context,
  int? currentId,
) async {
  final repo = await ref.read(notebookRepositoryProvider.future);
  final all = await repo.watchAll().first;
  if (!context.mounted) return null;
  final chosen = await showNotebookSheet(
    context,
    notebooks: all,
    selectedId: currentId,
  );
  if (chosen == null) {
    return context.mounted ? (notebook: null, none: true) : null;
  }
  return (notebook: chosen, none: false);
}

Future<String?> pickLocation(BuildContext context, String? current) =>
    showLocationDialog(context, current);
