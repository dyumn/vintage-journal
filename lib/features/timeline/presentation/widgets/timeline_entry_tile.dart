import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_textures.dart';
import 'package:vintage_journal/features/timeline/application/timeline_layout.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/axis_entry_tile.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/entry_card.dart';

/// One entry in the feed, in the Timeline Style layout the user chose.
class TimelineEntryTile extends ConsumerWidget {
  const TimelineEntryTile({super.key, required this.entry});

  final Entry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = ref.watch(timelineLayoutProvider);
    return KeyedSubtree(
      key: ValueKey('entry-${entry.id}'),
      child: layout == TimelineLayout.axis
          ? AxisEntryTile(entry: entry)
          : EntryCard(entry: entry),
    );
  }
}

/// Feed with no entries yet.
class EmptyTimeline extends StatelessWidget {
  const EmptyTimeline({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Stack(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.auto_stories_outlined,
                  size: 48,
                  color: colors.inkSecondary,
                ),
                const SizedBox(height: 16),
                Text('No entries yet', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  'Blank days are welcome here. Write when you are ready.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => context.push(AppRoutes.entryNew),
                  icon: const Icon(Icons.add),
                  label: const Text('Write the first entry'),
                ),
              ],
            ),
            Positioned(
              right: -54,
              bottom: -28,
              child: BotanicalIllustration(
                VintageIllustrations.ginkgo,
                width: 84,
                height: 84,
                opacity: 0.85,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
