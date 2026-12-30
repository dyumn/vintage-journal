import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/theme_settings.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/shell/application/spine_filter.dart';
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
                _SpineNavItem(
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
              _ThemeToggle(ink: ink),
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
                    onPressed: () =>
                        ref.read(spineFilterProvider.notifier).previousYear(),
                  ),
                  Expanded(
                    child: Text(
                      '${filter.year}',
                      key: const ValueKey('spine-year'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(color: ink),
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
                _MonthRow(
                  month: month,
                  hasEntries: monthsWithEntries.contains(month),
                  selected: filter.month == month,
                  ink: ink,
                  muted: muted,
                  onTap: () =>
                      ref.read(spineFilterProvider.notifier).toggleMonth(month),
                ),
              if (filter.month != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Center(
                    child: Text(
                      'Showing ${monthShort(DateTime(filter.year, filter.month!))} ${filter.year}',
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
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

class _SpineNavItem extends StatelessWidget {
  const _SpineNavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final ShellDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final ink = colors.onSpine;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        key: ValueKey('spine-nav-${destination.label}'),
        borderRadius: BorderRadius.circular(VintageRadii.pill),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? ink.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(VintageRadii.pill),
          ),
          child: Row(
            children: [
              Icon(
                selected ? destination.selectedIcon : destination.icon,
                size: 19,
                color: selected ? ink : ink.withValues(alpha: 0.72),
              ),
              const SizedBox(width: 10),
              Text(
                destination.label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? ink : ink.withValues(alpha: 0.78),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeToggle extends ConsumerWidget {
  const _ThemeToggle({required this.ink});

  final Color ink;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = ref.watch(themeSettingsProvider).brightness;
    final dark = brightness == Brightness.dark;
    return InkWell(
      key: const ValueKey('spine-theme-toggle'),
      borderRadius: BorderRadius.circular(VintageRadii.pill),
      onTap: () => ref
          .read(themeSettingsProvider.notifier)
          .setBrightness(dark ? Brightness.light : Brightness.dark),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                size: 18, color: ink.withValues(alpha: 0.82)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                dark ? 'Light mode' : 'Dark mode',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: ink.withValues(alpha: 0.82),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthRow extends StatelessWidget {
  const _MonthRow({
    required this.month,
    required this.hasEntries,
    required this.selected,
    required this.ink,
    required this.muted,
    required this.onTap,
  });

  final int month;
  final bool hasEntries;
  final bool selected;
  final Color ink;
  final Color muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = monthShort(DateTime(2020, month));
    return InkWell(
      key: ValueKey('spine-month-$month'),
      borderRadius: BorderRadius.circular(VintageRadii.pill),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 1.5),
        decoration: BoxDecoration(
          color: selected ? ink.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(VintageRadii.pill),
        ),
        child: Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasEntries ? ink.withValues(alpha: 0.85) : Colors.transparent,
                border: Border.all(
                  color: hasEntries ? ink.withValues(alpha: 0.85) : muted.withValues(alpha: 0.5),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: selected ? ink : ink.withValues(alpha: 0.72),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
