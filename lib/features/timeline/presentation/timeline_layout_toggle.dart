import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/features/timeline/application/timeline_layout.dart';

/// Classic / Axis switch for the Profile screen. Persists through
/// [timelineLayoutProvider].
class TimelineLayoutToggle extends ConsumerWidget {
  const TimelineLayoutToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = ref.watch(timelineLayoutProvider);
    final notifier = ref.read(timelineLayoutProvider.notifier);
    return Wrap(
      spacing: 8,
      children: [
        for (final value in TimelineLayout.values)
          ChoiceChip(
            label: Text(
              value == TimelineLayout.classic ? 'Classic' : 'Axis',
            ),
            selected: layout == value,
            onSelected: (_) => notifier.set(value),
          ),
      ],
    );
  }
}
