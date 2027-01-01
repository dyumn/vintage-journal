import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/shad_theme.dart';
import 'package:vintage_journal/core/theme/ui_text.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/widgets/tactile_motion.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/date_labels.dart';

class BackfillPill extends StatelessWidget {
  const BackfillPill({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return HoverLift(
      lift: 0,
      builder: (context, hovered) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: hovered
                ? Color.alphaBlend(
                    colors.accentPrimary.withValues(alpha: 0.14),
                    colors.bgElevated,
                  )
                : colors.bgElevated,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: hovered
                  ? colors.accentPrimary.withValues(alpha: 0.55)
                  : colors.borderHairline,
            ),
          ),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              child: Text(
                label,
                style: uiLabelStyle(
                  context,
                  size: 13,
                  weight: FontWeight.w500,
                  color: colors.inkPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BackfillCard extends StatelessWidget {
  const BackfillCard({super.key, required this.days});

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
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.inkSecondary,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final day in shown)
                  BackfillPill(
                    key: ValueKey('desktop-backfill-${day.toIso8601String()}'),
                    label: monthDayShort(day),
                    onTap: () => context.push(AppRoutes.entryNewFor(day)),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
