import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_textures.dart';
import 'package:vintage_journal/features/editor/application/editor_args.dart';
import 'package:vintage_journal/features/editor/application/quill_text.dart'
    show isSameDay;
import 'package:vintage_journal/features/timeline/application/timeline_providers.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/date_labels.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/desktop_companion_rail.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/desktop_entry_tile.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/desktop_folio_top.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/desktop_mood_strip.dart';

/// Phase 3.6 desktop Diary home: centered folio sheet + companion rail.
class DesktopHome extends StatelessWidget {
  const DesktopHome({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    return Scaffold(
      key: const ValueKey('desktop-home'),
      backgroundColor: colors.bgCanvas,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final showCompanion = screenWidth >= AppBreakpoint.desktopMin;
          final companionWidth = showCompanion ? DesktopPane.companion : 0.0;
          final centerPaneWidth = math.max(
            0.0,
            constraints.maxWidth - companionWidth,
          );
          final folioWidth = math.min(
            DesktopPane.folioMax,
            math.max(0.0, centerPaneWidth - 48),
          );
          final folioLeft = (centerPaneWidth - folioWidth) / 2;
          final folioRight = folioLeft + folioWidth;
          final canvasHeight = constraints.maxHeight;
          double clampX(double desired, double size) => desired
              .clamp(0.0, math.max(0.0, centerPaneWidth - size))
              .toDouble();
          double clampY(double desired, double size) =>
              desired.clamp(0.0, math.max(0.0, canvasHeight - size)).toDouble();

          return Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: Stack(
                    key: const ValueKey('desktop-botanical-layer'),
                    clipBehavior: Clip.hardEdge,
                    children: [
                      Positioned(
                        left: clampX(folioRight - 220, 340),
                        top: clampY(16, 340),
                        child: const BotanicalIllustration(
                          VintageIllustrations.sprig,
                          key: ValueKey('desktop-botanical-sprig'),
                          width: 340,
                          height: 340,
                          opacity: 0.12,
                          darkOpacity: 0.10,
                          screenBlend: true,
                        ),
                      ),
                      Positioned(
                        left: clampX(folioLeft - 110, 300),
                        top: clampY(canvasHeight - 360, 300),
                        child: const BotanicalIllustration(
                          VintageIllustrations.lavender,
                          key: ValueKey('desktop-botanical-lavender'),
                          width: 300,
                          height: 300,
                          opacity: 0.12,
                          darkOpacity: 0.10,
                          screenBlend: true,
                        ),
                      ),
                      Positioned(
                        left: clampX(folioRight - 190, 260),
                        top: clampY(canvasHeight - 300, 260),
                        child: const BotanicalIllustration(
                          VintageIllustrations.ginkgo,
                          key: ValueKey('desktop-botanical-ginkgo'),
                          width: 260,
                          height: 260,
                          opacity: 0.12,
                          darkOpacity: 0.10,
                          screenBlend: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Expanded(child: _CenterFolio()),
                  if (showCompanion)
                    const SizedBox(
                      width: DesktopPane.companion,
                      child: DesktopCompanionRail(),
                    ),
                ],
              ),
            ],
          );
        },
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
    final moodsById = {for (final mood in moods) mood.id: mood};

    final todayEntries = entries
        .where((entry) => isSameDay(entry.entryDate, today))
        .toList();
    final nonToday = entries
        .where((entry) => !isSameDay(entry.entryDate, today))
        .take(5)
        .toList();
    final hasEarlierThisMonth = nonToday.any(
      (entry) =>
          entry.entryDate.year == today.year &&
          entry.entryDate.month == today.month,
    );
    final recentLabel = hasEarlierThisMonth
        ? 'Earlier this month'
        : 'Recent entries';

    final isDark = theme.brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: DesktopPane.folioMax),
          child: Container(
            key: const ValueKey('desktop-folio'),
            padding: const EdgeInsets.fromLTRB(32, 22, 32, 30),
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
            child: Stack(
              children: [
                Column(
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
                    const SizedBox(height: 20),
                    DesktopDateHero(
                      today: today,
                      onWrite: () => context.push(AppRoutes.entryNew),
                      onTemplates: () => context.push(AppRoutes.templates),
                      onPrompt: (prompt) => context.push(
                        AppRoutes.entryNew,
                        extra: EditorArgs(
                          prefill: EditorPrefill(prompts: [prompt]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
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
                    const SizedBox(height: 18),
                    DesktopMoodStrip(
                      moods: moods,
                      onPick: (mood) => context.push(
                        AppRoutes.entryNew,
                        extra: EditorArgs(moodId: mood.id),
                      ),
                    ),
                    const SizedBox(height: 20),
                    DesktopSectionLabel(recentLabel),
                    if (nonToday.isEmpty)
                      Container(
                        key: const ValueKey('desktop-recent-empty'),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: colors.bgElevated,
                          borderRadius: BorderRadius.circular(
                            VintageRadii.card,
                          ),
                          border: Border.all(color: colors.borderHairline),
                        ),
                        child: Text(
                          'Earlier pages will gather here as you write.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.inkSecondary,
                          ),
                        ),
                      )
                    else
                      for (final entry in nonToday)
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
                ),
                const Positioned.fill(child: PaperGrainOverlay()),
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
