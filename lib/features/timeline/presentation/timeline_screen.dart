import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_glass.dart';
import 'package:vintage_journal/features/timeline/application/timeline_providers.dart';
import 'package:vintage_journal/features/timeline/presentation/desktop_home.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/backfill_strip.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/mobile_mood_checkin.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/month_header.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/timeline_entry_tile.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/timeline_header.dart';

/// Tab 1 — Diary timeline feed (plan §3.2-1): greeting header, backfill
/// strip, month dividers and the entry cards.
class TimelineScreen extends StatelessWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width >= AppBreakpoint.desktopMin) {
      return const DesktopHome();
    }
    return Scaffold(
      body: Consumer(
        builder: (context, ref, child) {
          final groups = ref.watch(timelineGroupsProvider);
          return SafeArea(
            bottom: false,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Stack(
                    children: [
                      const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: FrostedFadeEdge(height: 132),
                      ),
                      TimelineHeader(
                        onSearch: () => context.push(AppRoutes.search),
                        onTemplates: () => context.push(AppRoutes.templates),
                      ),
                    ],
                  ),
                ),
                const SliverToBoxAdapter(child: MobileMoodCheckin()),
                const SliverToBoxAdapter(child: BackfillStrip()),
                ...groups.when(
                  data: (groups) => groups.isEmpty
                      ? [
                          const SliverFillRemaining(
                            hasScrollBody: false,
                            child: EmptyTimeline(),
                          ),
                        ]
                      : [
                          for (final group in groups) ...[
                            SliverToBoxAdapter(
                              child: MonthHeader(month: group.month),
                            ),
                            SliverList.builder(
                              itemCount: group.entries.length,
                              itemBuilder: (context, index) =>
                                  TimelineEntryTile(
                                    entry: group.entries[index],
                                  ),
                            ),
                          ],
                        ],
                  loading: () => const [
                    SliverToBoxAdapter(child: SizedBox(height: 240)),
                  ],
                  error: (error, stackTrace) => [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text('Could not load entries: $error'),
                      ),
                    ),
                  ],
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          );
        },
      ),
    );
  }
}
