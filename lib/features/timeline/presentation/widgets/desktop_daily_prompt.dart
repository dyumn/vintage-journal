import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/theme/ui_text.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

/// Calm literary reflection prompts shown in the desktop date hero.
const List<String> dailyPrompts = [
  'What small detail quietly shaped your day?',
  'What are you carrying that you could set down?',
  'Where did you notice beauty today?',
  'What did you learn about yourself this week?',
  'What conversation is still echoing in your mind?',
  'Which ordinary moment deserved more attention?',
  'What are you grateful for that went unspoken?',
  'How did you make room for rest today?',
  'What did the light look like through your window today?',
  'Which memory visited you without being invited?',
  'What would you write if no one were reading?',
  'Where did you feel most like yourself today?',
  'What sound or scent anchored you to the present?',
  'What is one small thing you want to remember about this season?',
  'What have you been avoiding, and what would a gentle beginning look like?',
  'Which person or place shaped the mood of your day?',
  'What question are you living with right now?',
  'What felt heavier than it needed to?',
  'What are you looking forward to, however quietly?',
  'What would you tell yesterday’s self?',
];

/// Chosen once per app launch so the prompt stays steady while browsing.
final dailyPromptProvider = Provider<String>(
  (ref) => dailyPrompts[math.Random().nextInt(dailyPrompts.length)],
);

/// One-line Daily Prompt. Tapping the prompt opens a new entry pre-seeded
/// with that prompt.
class DesktopDailyPrompt extends ConsumerWidget {
  const DesktopDailyPrompt({super.key, required this.onOpen});

  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = VintageColors.of(context);
    final prompt = ref.watch(dailyPromptProvider);
    return Tooltip(
      message: 'Write from this prompt',
      child: InkWell(
        key: const ValueKey('desktop-daily-prompt-tap'),
        borderRadius: BorderRadius.circular(8),
        onTap: () => onOpen(prompt),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Text(
            prompt,
            key: const ValueKey('desktop-daily-prompt'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: uiLabelStyle(
              context,
              size: 14,
              weight: FontWeight.w400,
              color: colors.inkSecondary,
              letterSpacing: 0.1,
            ).copyWith(fontStyle: FontStyle.italic),
          ),
        ),
      ),
    );
  }
}
