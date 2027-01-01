import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/timeline/application/timeline_actions.dart';

enum _EntryMenuAction { favorite, moveNotebook, recycleBin }

const BoxConstraints _actionConstraints = BoxConstraints.tightFor(
  width: 34,
  height: 34,
);

/// Favorite heart, quick-add comment and the `...` overflow menu.
class EntryActions extends ConsumerWidget {
  const EntryActions({super.key, required this.entry});

  final Entry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = VintageColors.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: entry.isFavorite ? 'Remove favorite' : 'Favorite',
          iconSize: 18,
          padding: EdgeInsets.zero,
          constraints: _actionConstraints,
          visualDensity: VisualDensity.compact,
          icon: Icon(
            entry.isFavorite ? Icons.favorite : Icons.favorite_border,
            color: entry.isFavorite
                ? colors.accentPrimary
                : colors.inkSecondary,
          ),
          onPressed: () => unawaited(toggleFavorite(ref, entry)),
        ),
        IconButton(
          tooltip: 'Add comment',
          iconSize: 18,
          padding: EdgeInsets.zero,
          constraints: _actionConstraints,
          visualDensity: VisualDensity.compact,
          icon: Icon(Icons.add_comment_outlined, color: colors.inkSecondary),
          onPressed: () => showCommentSheet(context, ref, entry.id),
        ),
        SizedBox(
          width: 34,
          height: 34,
          child: PopupMenuButton<_EntryMenuAction>(
            tooltip: 'More actions',
            padding: EdgeInsets.zero,
            iconSize: 18,
            icon: Icon(Icons.more_horiz, color: colors.inkSecondary),
            onSelected: (action) => _handle(context, ref, action),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _EntryMenuAction.favorite,
                child: Text(entry.isFavorite ? 'Remove favorite' : 'Favorite'),
              ),
              const PopupMenuItem(
                value: _EntryMenuAction.moveNotebook,
                child: Text('Move to notebook…'),
              ),
              const PopupMenuItem(
                value: _EntryMenuAction.recycleBin,
                child: Text('Move to Recycle Bin'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handle(BuildContext context, WidgetRef ref, _EntryMenuAction action) {
    switch (action) {
      case _EntryMenuAction.favorite:
        unawaited(toggleFavorite(ref, entry));
      case _EntryMenuAction.moveNotebook:
        showMoveNotebookSheet(context, ref, entry);
      case _EntryMenuAction.recycleBin:
        unawaited(moveToRecycleBin(ref, entry));
    }
  }
}
