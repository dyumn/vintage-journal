import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/database_providers.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/sheets.dart';

/// Entry actions shared by both card layouts. Each one reads the repository
/// before its first await, so a disposed widget is never touched afterwards.

Future<void> toggleFavorite(WidgetRef ref, Entry entry) async {
  final repo = await ref.read(entryRepositoryProvider.future);
  await repo.setFavorite(entry.id, value: !entry.isFavorite);
}

Future<void> addComment(WidgetRef ref, int entryId, String body) async {
  final repo = await ref.read(entryRepositoryProvider.future);
  await repo.addComment(entryId, body);
}

Future<void> moveToNotebook(WidgetRef ref, Entry entry, int notebookId) async {
  final repo = await ref.read(entryRepositoryProvider.future);
  await repo.replace(entry.copyWith(notebookId: Value(notebookId)));
}

Future<void> moveToRecycleBin(WidgetRef ref, Entry entry) async {
  final repo = await ref.read(entryRepositoryProvider.future);
  await repo.moveToRecycleBin(entry.id);
}

Future<void> showCommentSheet(
  BuildContext context,
  WidgetRef ref,
  int entryId,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => CommentSheet(entryId: entryId),
  );
}

Future<void> showMoveNotebookSheet(
  BuildContext context,
  WidgetRef ref,
  Entry entry,
) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    builder: (context) => MoveNotebookSheet(entry: entry),
  );
}
