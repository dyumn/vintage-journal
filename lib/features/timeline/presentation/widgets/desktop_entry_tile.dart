import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/mood_symbols.dart';
import 'package:vintage_journal/core/theme/ui_text.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/widgets/tactile_motion.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/mood_badge.dart';

/// One tappable desktop entry card (today card or recent timeline tile).
class DesktopEntryTile extends StatelessWidget {
  const DesktopEntryTile({
    super.key,
    required this.entry,
    required this.mood,
    required this.metaLabel,
    required this.onTap,
  });

  final Entry entry;
  final Mood? mood;
  final String metaLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    final moodColor = mood == null
        ? null
        : parseHexColor(mood!.colorHex) ?? moodPastelTint(mood!.label);
    final preview = entry.bodyPlain.replaceAll('\n', ' ').trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: HoverLift(
        builder: (context, hovered) => AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: hovered
                ? Color.alphaBlend(
                    colors.accentPrimary.withValues(alpha: 0.07),
                    colors.bgElevated,
                  )
                : colors.bgElevated,
            borderRadius: BorderRadius.circular(VintageRadii.card),
            border: Border.all(
              color: hovered
                  ? colors.accentPrimary.withValues(alpha: 0.5)
                  : colors.borderHairline,
            ),
            boxShadow: hovered
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: theme.brightness == Brightness.dark
                            ? 0.22
                            : 0.06,
                      ),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : const [],
          ),
          child: Material(
            type: MaterialType.transparency,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(VintageRadii.card),
            ),
            child: InkWell(
              key: ValueKey('desktop-entry-${entry.id}'),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            entry.title.trim().isEmpty
                                ? 'Untitled page'
                                : entry.title,
                            style: theme.textTheme.titleMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (mood != null) ...[
                          const SizedBox(width: 10),
                          ShadBadge.secondary(
                            shape: const StadiumBorder(),
                            backgroundColor: Color.alphaBlend(
                              (moodColor ?? colors.accentPrimary).withValues(
                                alpha: 0.38,
                              ),
                              colors.bgSurface,
                            ),
                            foregroundColor: colors.inkPrimary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  moodSymbolForLabel(mood!.label),
                                  size: 12,
                                  color: colors.inkPrimary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  mood!.label,
                                  style: uiLabelStyle(
                                    context,
                                    size: 11.5,
                                    weight: FontWeight.w600,
                                    color: colors.inkPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        if (moodColor != null) ...[
                          Icon(
                            moodSymbolForLabel(mood!.label),
                            size: 13,
                            color: moodColor,
                          ),
                          const SizedBox(width: 5),
                        ],
                        Text(
                          metaLabel,
                          style: uiLabelStyle(
                            context,
                            size: 12.5,
                            weight: FontWeight.w500,
                            color: colors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                    if (preview.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        preview,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.inkSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
