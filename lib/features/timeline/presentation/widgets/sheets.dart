import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/timeline/application/timeline_actions.dart';
import 'package:vintage_journal/features/timeline/application/timeline_providers.dart';

/// Modal sheet: quick-add a comment (addendum) to an entry.
class CommentSheet extends ConsumerStatefulWidget {
  const CommentSheet({super.key, required this.entryId});

  final int entryId;

  @override
  ConsumerState<CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends ConsumerState<CommentSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final pending = addComment(ref, widget.entryId, text);
    Navigator.of(context).pop();
    await pending;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, insets + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Add a comment', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 2,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'A note to your past self…',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(VintageRadii.card),
              ),
            ),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: _save,
              child: const Text('Add comment'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Modal sheet: move an entry to another notebook.
class MoveNotebookSheet extends ConsumerWidget {
  const MoveNotebookSheet({super.key, required this.entry});

  final Entry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    final notebooks = ref.watch(notebooksProvider).asData?.value ?? const [];
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Text('Move to notebook', style: theme.textTheme.titleMedium),
          ),
          for (final notebook in notebooks)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              title: Text(notebook.name),
              trailing: notebook.id == entry.notebookId
                  ? Icon(Icons.check, color: colors.accentPrimary)
                  : null,
              onTap: () {
                final pending = moveToNotebook(ref, entry, notebook.id);
                Navigator.of(context).pop();
                unawaited(pending);
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
