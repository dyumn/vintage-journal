import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/timeline/application/timeline_providers.dart';

import 'mood_badge.dart';

/// Mood badge, title, body preview and the latest comment preview.
class EntryCardContent extends ConsumerWidget {
  const EntryCardContent({super.key, required this.entry});

  final Entry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    final mood = moodFor(ref, entry);
    final comments =
        ref.watch(entryCommentsProvider(entry.id)).asData?.value ??
            const <EntryComment>[];
    final latest = comments.isEmpty ? null : comments.last.body;
    final previewStyle = theme.textTheme.bodyMedium?.copyWith(
      color: colors.inkSecondary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (mood != null) MoodBadge(mood: mood),
        if (entry.title.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: mood == null ? 0 : 10),
            child: Text(
              entry.title,
              style: theme.textTheme.titleMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        if (entry.bodyPlain.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              entry.bodyPlain,
              style: previewStyle,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        if (latest != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.chat_bubble_outline,
                    size: 14,
                    color: colors.inkSecondary,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    latest,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
