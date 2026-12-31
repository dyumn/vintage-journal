import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/shad_theme.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_label.dart';
import 'package:vintage_journal/features/timeline/application/timeline_providers.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/date_labels.dart';

/// Right companion rail of the 3-pane desktop home (`>= 1100 px`).
class DesktopCompanionRail extends ConsumerWidget {
  const DesktopCompanionRail({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = VintageColors.of(context);
    final today = ref.watch(nowProvider);
    final entries = ref.watch(entriesProvider).asData?.value ?? const <Entry>[];
    final blankDays = ref.watch(blankDaysProvider).asData?.value ?? const <DateTime>[];
    final latest = entries.isEmpty ? null : entries.first;
    final onThisDay = entries.where((entry) {
      return entry.entryDate.year != today.year &&
          entry.entryDate.month == today.month &&
          entry.entryDate.day == today.day;
    }).toList();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bgCanvas,
        border: Border(left: BorderSide(color: colors.borderHairline)),
      ),
      child: SingleChildScrollView(
        key: const ValueKey('desktop-companion-rail'),
        padding: const EdgeInsets.fromLTRB(18, 24, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _MemoryCard(latest: latest),
            const SizedBox(height: 16),
            _QuoteCard(onThisDay: onThisDay),
            const SizedBox(height: 16),
            _BackfillCard(days: blankDays),
          ],
        ),
      ),
    );
  }
}

class _MemoryCard extends StatelessWidget {
  const _MemoryCard({required this.latest});

  final Entry? latest;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    final entry = latest;
    return ShadCard(
      key: const ValueKey('desktop-memory-card'),
      padding: const EdgeInsets.all(12),
      backgroundColor: colors.bgSurface,
      radius: BorderRadius.circular(VintageRadii.card),
      border: vintageCardBorder(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 168,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(VintageRadii.card),
              border: Border.all(color: colors.borderHairline),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.alphaBlend(
                    colors.accentPrimary.withValues(alpha: 0.20),
                    colors.bgElevated,
                  ),
                  colors.bgElevated,
                ],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.local_cafe_outlined, size: 38, color: colors.inkSecondary),
                const SizedBox(height: 8),
                Text(
                  'A quiet moment',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            entry == null
                ? 'TODAY — A page waiting to be written'
                : 'TODAY — ${entry.title.trim().isEmpty ? 'Untitled page' : entry.title}',
            style: theme.textTheme.labelMedium?.copyWith(color: colors.inkPrimary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.onThisDay});

  final List<Entry> onThisDay;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    final italic = theme.textTheme.titleMedium?.copyWith(
      fontStyle: FontStyle.italic,
      color: colors.inkPrimary,
      height: 1.45,
    );
    final memory = onThisDay.isEmpty ? null : onThisDay.first;
    return ShadCard(
      key: const ValueKey('desktop-quote-card'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      backgroundColor: colors.bgSurface,
      radius: BorderRadius.circular(VintageRadii.card),
      border: vintageCardBorder(colors),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.format_quote, color: colors.accentPrimary, size: 22),
          const SizedBox(height: 8),
          if (memory != null) ...[
            const VintageLabel('On this day'),
            const SizedBox(height: 6),
            Text(
              '“${memory.title.trim().isEmpty ? 'A page from another year' : memory.title}”',
              textAlign: TextAlign.center,
              style: italic,
            ),
            if (memory.bodyPlain.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                memory.bodyPlain.trim(),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: colors.inkSecondary),
              ),
            ],
          ] else
            Text(
              '“The days you notice are the days you keep.”',
              textAlign: TextAlign.center,
              style: italic,
            ),
          const SizedBox(height: 8),
          Icon(Icons.format_quote, color: colors.accentPrimary, size: 22),
        ],
      ),
    );
  }
}

class _BackfillCard extends StatelessWidget {
  const _BackfillCard({required this.days});

  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    final shown = days.take(4).toList();
    return ShadCard(
      key: const ValueKey('desktop-backfill-card'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      backgroundColor: colors.bgSurface,
      radius: BorderRadius.circular(VintageRadii.card),
      border: vintageCardBorder(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'A few days to return to',
            style: theme.textTheme.titleSmall?.copyWith(
              color: colors.inkPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (shown.isEmpty)
            Text(
              'Every recent day has a page.',
              style: theme.textTheme.bodySmall?.copyWith(color: colors.inkSecondary),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final day in shown)
                  ShadBadge.outline(
                    key: ValueKey('desktop-backfill-${day.toIso8601String()}'),
                    shape: const StadiumBorder(),
                    backgroundColor: colors.bgElevated,
                    foregroundColor: colors.inkPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    onPressed: () => context.push(AppRoutes.entryNewFor(day)),
                    child: Text(
                      monthDayShort(day),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.inkPrimary,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
