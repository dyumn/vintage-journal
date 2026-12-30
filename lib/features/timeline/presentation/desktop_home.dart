import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/application/editor_args.dart';
import 'package:vintage_journal/features/editor/application/quill_text.dart' show isSameDay;
import 'package:vintage_journal/features/shell/application/spine_filter.dart';
import 'package:vintage_journal/features/timeline/application/timeline_providers.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/date_labels.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/desktop_companion_rail.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/desktop_entry_tile.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/desktop_folio_top.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/desktop_mood_strip.dart';

/// Phase 3.5 desktop Diary home: centered folio sheet + companion rail.
class DesktopHome extends StatelessWidget {
  const DesktopHome({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      key: const ValueKey('desktop-home'),
      backgroundColor: colors.bgCanvas,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Expanded(child: _CenterFolio()),
          if (width >= AppBreakpoint.desktopMin)
            const SizedBox(
              width: DesktopPane.companion,
              child: DesktopCompanionRail(),
            ),
        ],
      ),
    );
  }
}

class _CenterFolio extends ConsumerWidget {
  const _CenterFolio();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    final today = ref.watch(nowProvider);
    final entries = ref.watch(entriesProvider).asData?.value ?? const <Entry>[];
    final moods = ref.watch(moodsProvider).asData?.value ?? const <Mood>[];
    final notebooks =
        ref.watch(notebooksProvider).asData?.value ?? const <Notebook>[];
    final filter = ref.watch(spineFilterProvider);
    final moodsById = {for (final mood in moods) mood.id: mood};

    final todayEntries = entries
        .where((entry) => isSameDay(entry.entryDate, today))
        .toList();
    final visible = entries.where((entry) {
      if (entry.entryDate.year != filter.year) return false;
      if (filter.month != null && entry.entryDate.month != filter.month) {
        return false;
      }
      return true;
    }).toList();
    final recent = visible
        .where((entry) => !isSameDay(entry.entryDate, today))
        .take(6)
        .toList();

    final isDark = theme.brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: DesktopPane.folioMax),
          child: Container(
            key: const ValueKey('desktop-folio'),
            padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
            decoration: BoxDecoration(
              color: colors.bgSurface,
              borderRadius: BorderRadius.circular(VintageRadii.folio),
              border: Border.all(color: colors.borderHairline),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.32 : 0.08),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DesktopFolioTopBar(
                  notebookName: notebooks.isEmpty
                      ? 'Vintage Journal'
                      : notebooks.first.name,
                  onSearch: () => context.push(AppRoutes.search),
                ),
                const SizedBox(height: 14),
                Divider(color: colors.borderHairline, height: 1),
                const SizedBox(height: 18),
                DesktopDateHero(
                  today: today,
                  onWrite: () => context.push(AppRoutes.entryNew),
                ),
                const SizedBox(height: 28),
                const DesktopSectionLabel("Today's entries"),
                if (todayEntries.isEmpty)
                  DesktopEmptyToday(
                    onWrite: () => context.push(AppRoutes.entryNew),
                  )
                else
                  for (final entry in todayEntries)
                    DesktopEntryTile(
                      entry: entry,
                      mood: entry.moodId == null
                          ? null
                          : moodsById[entry.moodId],
                      metaLabel: _clock(entry.createdAt),
                      onTap: () =>
                          context.push(AppRoutes.entryEdit(entry.id)),
                    ),
                if (recent.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  DesktopSectionLabel(
                    filter.month == null
                        ? 'Recent entries'
                        : '${monthShort(DateTime(filter.year, filter.month!))} ${filter.year}',
                  ),
                  for (final entry in recent)
                    DesktopEntryTile(
                      entry: entry,
                      mood: entry.moodId == null
                          ? null
                          : moodsById[entry.moodId],
                      metaLabel:
                          '${monthDayShort(entry.entryDate)}, ${entry.entryDate.year}',
                      onTap: () =>
                          context.push(AppRoutes.entryEdit(entry.id)),
                    ),
                ],
                const SizedBox(height: 14),
                DesktopMoodStrip(
                  moods: moods,
                  onPick: (mood) => context.push(
                    AppRoutes.entryNew,
                    extra: EditorArgs(moodId: mood.id),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _clock(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minutes = time.minute.toString().padLeft(2, '0');
  final suffix = time.hour < 12 ? 'AM' : 'PM';
  return '${hour.toString().padLeft(2, '0')}:$minutes $suffix';
}
