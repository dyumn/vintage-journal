import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_textures.dart';
import 'package:vintage_journal/features/shell/application/spine_filter.dart';
import 'package:vintage_journal/features/shell/presentation/desktop_spine_parts.dart';
import 'package:vintage_journal/features/shell/presentation/shell_destinations.dart';
import 'package:vintage_journal/features/timeline/application/timeline_providers.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/date_labels.dart';

/// Left cloth spine for the desktop 3-pane home (`>= 1100 px`): monogram,
/// primary navigation, quick theme toggle and the `< 2026 >` month jumper.
class DesktopSpine extends ConsumerWidget {
  const DesktopSpine({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    final filter = ref.watch(spineFilterProvider);
    final entries = ref.watch(entriesProvider).asData?.value ?? const [];
    final monthsWithEntries = {
      for (final entry in entries)
        if (entry.entryDate.year == filter.year) entry.entryDate.month,
    };
    final ink = colors.onSpine;
    final muted = ink.withValues(alpha: 0.62);

    return Material(
      key: const ValueKey('desktop-spine'),
      color: colors.spine,
      child: SizedBox(
        width: DesktopPane.spine,
        height: double.infinity,
        child: LinenSpineSurface(
          color: colors.spine,
          child: SafeArea(
            right: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_stories_outlined, color: ink, size: 26),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Vintage Journal',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: ink,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Divider(color: ink.withValues(alpha: 0.14), height: 1),
                  const SizedBox(height: 14),
                  for (var i = 0; i < shellDestinations.length; i++)
                    SpineNavItem(
                      destination: shellDestinations[i],
                      selected: shell.currentIndex == i,
                      onTap: () => shell.goBranch(
                        i,
                        initialLocation: i == shell.currentIndex,
                      ),
                    ),
                  const SizedBox(height: 10),
                  Divider(color: ink.withValues(alpha: 0.14), height: 1),
                  const SizedBox(height: 10),
                  SpineThemeToggle(ink: ink),
                  const SizedBox(height: 8),
                  Divider(color: ink.withValues(alpha: 0.14), height: 1),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      IconButton(
                        key: const ValueKey('year-prev'),
                        tooltip: 'Previous year',
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.chevron_left, color: muted),
                        onPressed: () => ref
                            .read(spineFilterProvider.notifier)
                            .previousYear(),
                      ),
                      Expanded(
                        child: Text(
                          '${filter.year}',
                          key: const ValueKey('spine-year'),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: ink,
                          ),
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('year-next'),
                        tooltip: 'Next year',
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.chevron_right, color: muted),
                        onPressed: () =>
                            ref.read(spineFilterProvider.notifier).nextYear(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  for (var month = 1; month <= 12; month++)
                    SpineMonthRow(
                      month: month,
                      hasEntries: monthsWithEntries.contains(month),
                      selected: filter.month == month,
                      ink: ink,
                      muted: muted,
                      onTap: () => ref
                          .read(spineFilterProvider.notifier)
                          .toggleMonth(month),
                    ),
                  if (filter.month != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Center(
                        child: Text(
                          'Showing ${monthShort(DateTime(filter.year, filter.month!))} ${filter.year}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: muted,
                          ),
                        ),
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
