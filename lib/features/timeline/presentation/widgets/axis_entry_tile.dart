import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/timeline/application/timeline_providers.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/dotted_line_painter.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/entry_actions.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/entry_card_content.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/mood_badge.dart';

import 'date_labels.dart';

/// Axis layout: date on the left, a dotted vertical timeline with a mood
/// node, and the entry card on the right.
class AxisEntryTile extends ConsumerWidget {
  const AxisEntryTile({super.key, required this.entry});

  final Entry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    final mood = moodFor(ref, entry);
    final nodeColor = mood == null
        ? colors.inkSecondary
        : parseHexColor(mood.colorHex) ?? colors.accentPrimary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 44,
              child: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${entry.entryDate.day}',
                      style: theme.textTheme.headlineSmall,
                    ),
                    Text(
                      weekdayShort(entry.entryDate),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 20,
              child: CustomPaint(
                painter: DottedLinePainter(color: colors.borderHairline),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 18),
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: nodeColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.bgCanvas, width: 2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: colors.bgSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colors.borderHairline.withValues(
                      alpha: theme.brightness == Brightness.dark ? 0.28 : 0.38,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: theme.brightness == Brightness.dark
                            ? 0.22
                            : 0.05,
                      ),
                      blurRadius: 16,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Material(
                  type: MaterialType.transparency,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: InkWell(
                    onTap: () => context.push(AppRoutes.entryEdit(entry.id)),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 6, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (mood != null)
                                MoodBadge(mood: mood, compact: true),
                              const Spacer(),
                              EntryActions(entry: entry),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 10, right: 12),
                            child: EntryCardContent(
                              entry: entry,
                              showMood: false,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
