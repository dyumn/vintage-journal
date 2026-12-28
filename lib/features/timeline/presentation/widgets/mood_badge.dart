import 'package:flutter/material.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

/// `#RRGGBB` (or `#AARRGGBB`) to [Color]; null when malformed.
Color? parseHexColor(String hex) {
  final buffer = StringBuffer();
  if (hex.length == 7) buffer.write('0xFF');
  buffer.write(hex.replaceFirst('#', ''));
  final value = int.tryParse(buffer.toString(), radix: 16);
  return value == null ? null : Color(value);
}

/// Mood pill: the mood's pastel tinted over the paper, labelled with its name.
class MoodBadge extends StatelessWidget {
  const MoodBadge({super.key, required this.mood});

  final Mood mood;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    final tint = parseHexColor(mood.colorHex) ?? colors.accentPrimary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Color.alphaBlend(tint.withValues(alpha: 0.32), colors.bgElevated),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        mood.label,
        style: theme.textTheme.labelLarge?.copyWith(color: colors.inkPrimary),
      ),
    );
  }
}
