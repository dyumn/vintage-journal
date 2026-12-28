import 'package:flutter/material.dart';
import 'package:vintage_journal/core/widgets/phase_stub_screen.dart';

/// Clean stub until Phase 5 (stats, streaks, mood chart, on-this-day).
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhaseStubScreen(
      title: 'Review',
      phase: 5,
      icon: Icons.insights_outlined,
      description: 'Total diaries, streaks, mood changes and throwbacks.',
    );
  }
}
