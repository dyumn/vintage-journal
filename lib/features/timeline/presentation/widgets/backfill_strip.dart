import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/ui_text.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/timeline/application/timeline_providers.dart';

import 'date_labels.dart';

/// Gentle Backfill Strip: a single horizontal row of compact chips for the
/// recent days without an entry. A chip opens a new entry for that day.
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
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'A few days to return to',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.inkPrimary,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints.tightFor(
                  width: 34,
                  height: 34,
                ),
                padding: EdgeInsets.zero,
                tooltip: collapsed ? 'Show days' : 'Hide days',
                icon: Icon(
                  collapsed ? Icons.expand_more : Icons.expand_less,
                  size: 20,
                ),
                onPressed: () =>
                    ref.read(stripCollapsedProvider.notifier).toggle(),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 40),
            child: Text(
              'Blank days are welcome here.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.inkSecondary,
              ),
            ),
          ),
          if (!collapsed)
            Padding(
              padding: const EdgeInsets.only(top: 10, right: 40),
              child: SizedBox(
                height: 36,
                child: ListView.separated(
                  key: const ValueKey('mobile-backfill-list'),
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  cacheExtent: 1000,
                  itemCount: days.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final day = days[index];
                    return ActionChip(
                      key: ValueKey('backfill-${day.toIso8601String()}'),
                      avatar: Icon(
                        Icons.edit_outlined,
                        size: 14,
                        color: colors.accentPrimary,
                      ),
                      label: Text('${weekdayShort(day)} ${day.day}'),
                      labelStyle: uiLabelStyle(
                        context,
                        size: 12.5,
                        weight: FontWeight.w500,
                        color: colors.inkPrimary,
                      ),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      backgroundColor: colors.bgElevated,
                      side: BorderSide(
                        color: colors.borderHairline.withValues(alpha: 0.6),
                      ),
                      shape: const StadiumBorder(),
                      onPressed: () => context.push(AppRoutes.entryNewFor(day)),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
