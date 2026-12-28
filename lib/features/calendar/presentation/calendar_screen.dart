import 'package:flutter/material.dart';
import 'package:vintage_journal/core/widgets/phase_stub_screen.dart';

/// Clean stub until Phase 4 (dual Photo/Mood calendar, multi-year day view).
class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhaseStubScreen(
      title: 'Calendar',
      phase: 4,
      icon: Icons.calendar_month_outlined,
      description: 'Photo and mood calendars, jump-to-today and the '
          'multi-year view of one calendar day.',
    );
  }
}
