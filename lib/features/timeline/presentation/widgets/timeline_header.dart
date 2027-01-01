import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vintage_journal/core/theme/theme_settings.dart';
import 'package:vintage_journal/core/theme/ui_text.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/timeline/application/timeline_layout.dart';
import 'package:vintage_journal/features/timeline/application/timeline_providers.dart';

import 'date_labels.dart';

typedef Greeting = ({String text, IconData icon});

/// Time-of-day greeting: Good morning / afternoon / evening.
Greeting greetingFor(DateTime now) {
  final hour = now.hour;
  if (hour < 12) {
    return (text: 'Good morning', icon: Icons.wb_sunny_outlined);
  }
  if (hour < 17) {
    return (text: 'Good afternoon', icon: Icons.wb_sunny);
  }
  return (text: 'Good evening', icon: Icons.nights_stay_outlined);
}

/// `Friday, Jan 1` — warm date subtitle under the greeting.
String headerDateLabel(DateTime date) =>
    '${weekdayLongName(date)}, ${monthShort(date)} ${date.day}';

/// Mobile diary header: warm greeting + date, Search, Classic/Axis toggle
/// and a quick Light/Dark theme button.
class TimelineHeader extends ConsumerWidget {
  const TimelineHeader({
    super.key,
    required this.onSearch,
    required this.onTemplates,
  });

  final VoidCallback onSearch;
  final VoidCallback onTemplates;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    final today = ref.watch(nowProvider);
    final greeting = greetingFor(today);
    final dark = ref.watch(themeSettingsProvider).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  greeting.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              IconButton(
                tooltip: 'Search',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.search),
                onPressed: onSearch,
              ),
              IconButton(
                key: const ValueKey('mobile-templates'),
                tooltip: 'Templates',
                visualDensity: VisualDensity.compact,
                icon: const Icon(LucideIcons.layoutTemplate),
                onPressed: onTemplates,
              ),
              IconButton(
                key: const ValueKey('mobile-theme-toggle'),
                tooltip: dark ? 'Switch to light mode' : 'Switch to dark mode',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                ),
                onPressed: () => ref
                    .read(themeSettingsProvider.notifier)
                    .setBrightness(dark ? Brightness.light : Brightness.dark),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  headerDateLabel(today),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.inkSecondary,
                  ),
                ),
              ),
              const _HeaderLayoutToggle(),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderLayoutToggle extends ConsumerWidget {
  const _HeaderLayoutToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = ref.watch(timelineLayoutProvider);
    final colors = VintageColors.of(context);
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: colors.bgElevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.borderHairline.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LayoutSegment(
            label: 'Classic',
            selected: layout == TimelineLayout.classic,
            onTap: () => ref
                .read(timelineLayoutProvider.notifier)
                .set(TimelineLayout.classic),
          ),
          const SizedBox(width: 2),
          _LayoutSegment(
            label: 'Axis',
            selected: layout == TimelineLayout.axis,
            onTap: () => ref
                .read(timelineLayoutProvider.notifier)
                .set(TimelineLayout.axis),
          ),
        ],
      ),
    );
  }
}

class _LayoutSegment extends StatelessWidget {
  const _LayoutSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    return Material(
      color: selected ? colors.accentPrimary : Colors.transparent,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('header-layout-${label.toLowerCase()}'),
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Text(
            label,
            style: uiLabelStyle(
              context,
              size: 12.5,
              weight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected
                  ? theme.colorScheme.onPrimary
                  : colors.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
