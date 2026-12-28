import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_label.dart';
import 'package:vintage_journal/features/timeline/application/timeline_providers.dart';

import 'date_labels.dart';

/// Gentle Backfill Strip: collapsible pills for the recent days without an
/// entry. A pill opens a new entry for that day.
class BackfillStrip extends ConsumerWidget {
  const BackfillStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    final days = ref.watch(blankDaysProvider).asData?.value;
    if (days == null || days.isEmpty) return const SizedBox.shrink();
    final collapsed = ref.watch(stripCollapsedProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: VintageLabel('A few days to return to')),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: collapsed ? 'Show days' : 'Hide days',
                icon: Icon(collapsed ? Icons.expand_more : Icons.expand_less),
                onPressed: () => ref.read(stripCollapsedProvider.notifier).toggle(),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 40),
            child: Text(
              'Blank days are welcome here.',
              style: theme.textTheme.bodySmall,
            ),
          ),
          if (!collapsed)
            Padding(
              padding: const EdgeInsets.only(top: 10, right: 40),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final day in days)
                    ActionChip(
                      avatar: Icon(
                        Icons.edit_outlined,
                        size: 16,
                        color: colors.accentPrimary,
                      ),
                      label: Text('${weekdayShort(day)} ${day.day}'),
                      onPressed: () => context.push(AppRoutes.entryNewFor(day)),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
