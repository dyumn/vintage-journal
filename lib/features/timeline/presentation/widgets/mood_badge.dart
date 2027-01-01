import 'package:flutter/material.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/theme/mood_symbols.dart';
import 'package:vintage_journal/core/theme/ui_text.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

/// `#RRGGBB` (or `#AARRGGBB`) to [Color]; null when malformed.
Color? parseHexColor(String hex) {
  final buffer = StringBuffer();
  if (hex.length == 7) buffer.write('0xFF');
  buffer.write(hex.replaceFirst('#', ''));
  final value = int.tryParse(buffer.toString(), radix: 16);
  return value == null ? null : Color(value);
}

/// Mood pill: the mood's pastel tinted over the paper, symbolic icon and name.
class MoodBadge extends StatelessWidget {
  const MoodBadge({super.key, required this.mood, this.compact = false});

  final Mood mood;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final tint = parseHexColor(mood.colorHex) ?? moodPastelTint(mood.label);
    final iconSize = compact ? 12.0 : 13.0;
    return Container(
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 8, vertical: 3)
          : const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          tint.withValues(alpha: compact ? 0.42 : 0.34),
          colors.bgElevated,
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tint.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            moodSymbolForLabel(mood.label),
            size: iconSize,
            color: colors.inkPrimary,
          ),
          SizedBox(width: compact ? 4 : 5),
          Flexible(
            child: Text(
              mood.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: uiLabelStyle(
                context,
                size: compact ? 12.5 : 14,
                weight: FontWeight.w600,
                color: colors.inkPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
