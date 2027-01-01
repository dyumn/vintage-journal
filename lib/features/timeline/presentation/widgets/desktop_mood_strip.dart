import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/mood_symbols.dart';
import 'package:vintage_journal/core/theme/shad_theme.dart';
import 'package:vintage_journal/core/theme/ui_text.dart';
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

class _MoodPill extends StatefulWidget {
  const _MoodPill({required this.mood, required this.onTap});

  final Mood mood;
  final VoidCallback onTap;

  @override
  State<_MoodPill> createState() => _MoodPillState();
}

class _MoodPillState extends State<_MoodPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final mood = widget.mood;
    final tint = parseHexColor(mood.colorHex) ?? moodPastelTint(mood.label);
    final fillAlpha = _hovered ? 0.62 : 0.46;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            tint.withValues(alpha: fillAlpha),
            _hovered
                ? Color.alphaBlend(
                    colors.accentPrimary.withValues(alpha: 0.06),
                    colors.bgSurface,
                  )
                : colors.bgSurface,
          ),
          borderRadius: BorderRadius.circular(VintageRadii.pill),
          border: Border.all(
            color: _hovered
                ? colors.accentPrimary.withValues(alpha: 0.7)
                : tint.withValues(alpha: 0.55),
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          clipBehavior: Clip.antiAlias,
          shape: const StadiumBorder(),
          child: InkWell(
            key: ValueKey('mood-pill-${mood.id}'),
            customBorder: const StadiumBorder(),
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    moodSymbolForLabel(mood.label),
                    size: 15,
                    color: colors.inkPrimary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    mood.label,
                    style: uiLabelStyle(
                      context,
                      size: 13,
                      weight: FontWeight.w600,
                      color: colors.inkPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
