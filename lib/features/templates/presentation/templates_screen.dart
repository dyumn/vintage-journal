import 'package:flutter/material.dart';
import 'package:vintage_journal/core/widgets/phase_stub_screen.dart';

/// Clean stub until Phase 3 (templates builder + Inspiration prompts).
class TemplatesScreen extends StatelessWidget {
  const TemplatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhaseStubScreen(
      title: 'Diary Templates',
      phase: 3,
      icon: Icons.layers_outlined,
      description: 'Four-panel diary, 3-2-1 Journal, Three-line diary, '
          'Daily Log, plus Inspiration prompts.',
    );
  }
}
