import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/timeline/application/timeline_providers.dart';

import 'date_labels.dart';
import 'entry_actions.dart';
import 'entry_card_content.dart';
import 'mood_badge.dart';

/// Classic layout: soft, natural mobile card with the date and compact pastel
/// mood pill aligned on the top row.
class EntryCard extends ConsumerWidget {
  const EntryCard({super.key, required this.entry});

  final Entry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    final dark = theme.brightness == Brightness.dark;
    final mood = moodFor(ref, entry);
    const radius = BorderRadius.all(Radius.circular(14));

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Container(
        key: ValueKey('entry-card-${entry.id}'),
        decoration: BoxDecoration(
          color: colors.bgSurface,
          borderRadius: radius,
          border: Border.all(
            color: colors.borderHairline.withValues(alpha: dark ? 0.28 : 0.38),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.22 : 0.055),
              blurRadius: 16,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(borderRadius: radius),
          child: InkWell(
            onTap: () => context.push(AppRoutes.entryEdit(entry.id)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 6, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Text(
                              '${entry.entryDate.day}',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontSize: 24,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              weekdayShort(entry.entryDate),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.inkSecondary,
                              ),
                            ),
                            if (mood != null) ...[
                              const SizedBox(width: 10),
                              Flexible(
                                child: MoodBadge(mood: mood, compact: true),
                              ),
                            ],
                          ],
                        ),
                      ),
                      EntryActions(entry: entry),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: EntryCardContent(entry: entry, showMood: false),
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
