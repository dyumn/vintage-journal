import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/shad_theme.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/mood_badge.dart';

/// `"How are you feeling?"` strip with the 8 pastel mood pills.
class DesktopMoodStrip extends StatelessWidget {
  const DesktopMoodStrip({
    super.key,
    required this.moods,
    required this.onPick,
  });

  final List<Mood> moods;
  final ValueChanged<Mood> onPick;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    if (moods.isEmpty) return const SizedBox.shrink();
    return ShadCard(
      key: const ValueKey('desktop-mood-strip'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      backgroundColor: colors.bgElevated,
      radius: BorderRadius.circular(VintageRadii.card),
      border: vintageCardBorder(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'How are you feeling?',
            style: theme.textTheme.titleSmall?.copyWith(
              fontStyle: FontStyle.italic,
              color: colors.inkPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final mood in moods)
                _MoodPill(mood: mood, onTap: () => onPick(mood)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MoodPill extends StatelessWidget {
  const _MoodPill({required this.mood, required this.onTap});

  final Mood mood;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    final tint = parseHexColor(mood.colorHex) ?? colors.accentPrimary;
    return Material(
      color: Color.alphaBlend(tint.withValues(alpha: 0.46), colors.bgSurface),
      shape: StadiumBorder(side: BorderSide(color: tint.withValues(alpha: 0.55))),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('mood-pill-${mood.id}'),
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: tint,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.bgSurface, width: 1.5),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                mood.label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
