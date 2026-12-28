import 'package:flutter/material.dart';
import 'package:vintage_journal/core/widgets/phase_stub_screen.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/date_labels.dart';

/// Clean stub until Phase 3 (rich editor). Shows the day a backfill pill or
/// the `+` button opened it for.
class EntryEditorScreen extends StatelessWidget {
  const EntryEditorScreen({super.key, this.date});

  /// Day the new entry is for; null for today.
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final day = date;
    return PhaseStubScreen(
      title: 'New entry',
      phase: 3,
      icon: Icons.edit_outlined,
      description: 'Rich text, date and mood header, weather, tags, '
          'notebook, photos, audio and video.',
      detail: day == null
          ? 'For today'
          : 'For ${weekdayShort(day)} ${day.day} ${monthShort(day)} ${day.year}',
    );
  }
}
