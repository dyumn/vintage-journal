import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/timeline/application/timeline_layout.dart';

/// Classic / Axis vintage segmented switch for the Profile screen. Persists
/// through [timelineLayoutProvider].
class TimelineLayoutToggle extends ConsumerWidget {
  const TimelineLayoutToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = ref.watch(timelineLayoutProvider);
    final notifier = ref.read(timelineLayoutProvider.notifier);
    final colors = VintageColors.of(context);
    final onAccent = Theme.of(context).colorScheme.onPrimary;
    return SegmentedButton<TimelineLayout>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(
          value: TimelineLayout.classic,
          label: Text('Classic'),
          icon: Icon(Icons.view_agenda_outlined, size: 18),
        ),
        ButtonSegment(
          value: TimelineLayout.axis,
          label: Text('Axis'),
          icon: Icon(Icons.timeline, size: 18),
        ),
      ],
      selected: {layout},
      onSelectionChanged: (selection) => notifier.set(selection.first),
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VintageRadii.card),
          ),
        ),
        side: WidgetStatePropertyAll(
          BorderSide(color: colors.borderHairline),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.accentPrimary
              : colors.bgElevated,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? onAccent
              : colors.inkSecondary,
        ),
      ),
    );
  }
}
