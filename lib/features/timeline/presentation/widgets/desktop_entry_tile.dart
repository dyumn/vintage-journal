import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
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
    final moodColor = mood == null ? null : parseHexColor(mood!.colorHex);
    final preview = entry.bodyPlain.replaceAll('\n', ' ').trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: colors.bgElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VintageRadii.card),
          side: BorderSide(color: colors.borderHairline),
        ),
        clipBehavior: Clip.antiAlias,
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
                        entry.title.trim().isEmpty ? 'Untitled page' : entry.title,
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
                          (moodColor ?? colors.accentPrimary)
                              .withValues(alpha: 0.36),
                          colors.bgSurface,
                        ),
                        foregroundColor: colors.inkPrimary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        child: Text(
                          mood!.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.inkPrimary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    if (moodColor != null) ...[
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(color: moodColor, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      metaLabel,
                      style: theme.textTheme.bodySmall?.copyWith(color: colors.inkSecondary),
                    ),
                  ],
                ),
                if (preview.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    preview,
                    style: theme.textTheme.bodyMedium?.copyWith(color: colors.inkSecondary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
