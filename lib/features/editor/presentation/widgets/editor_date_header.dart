import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/application/quill_text.dart';

const List<String> _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String weekdayLong(DateTime d) => _weekdays[d.weekday - 1];

/// Whether the date row is tappable (opens the date picker).
typedef DateTap = Future<void> Function();

/// Large day number + weekday + `YYYY.MM`, all opening the date picker.
/// On desktop the optional [trailing] slot carries the mood trigger and the
/// weekday uses its compact three-letter form.
class EditorDateHeader extends StatelessWidget {
  const EditorDateHeader({
    super.key,
    required this.date,
    required this.onPickDate,
    this.caption,
    this.trailing,
    this.compactWeekday = false,
  });

  final DateTime date;
  final VoidCallback onPickDate;

  /// `For today` / `For Sat 19 Dec 2026`.
  final String? caption;
  final Widget? trailing;
  final bool compactWeekday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    final captionStyle = theme.textTheme.bodySmall?.copyWith(
      color: colors.inkSecondary,
    );
    final weekday = compactWeekday ? _shortWeekday(date) : weekdayLong(date);
    return InkWell(
      key: const ValueKey('editor-date'),
      borderRadius: BorderRadius.circular(VintageRadii.card),
      onTap: onPickDate,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '${date.day}',
              key: const ValueKey('editor-day-number'),
              style: theme.textTheme.displayMedium?.copyWith(
                color: colors.inkPrimary,
                height: 1,
                fontSize: trailing == null ? 40 : 46,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    weekday,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.inkPrimary,
                      fontSize: trailing == null ? 18 : 20,
                    ),
                  ),
                  Text(
                    yearMonth(date),
                    key: const ValueKey('editor-year-month'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.inkSecondary,
                      letterSpacing: 0.4,
                    ),
                  ),
                  if (caption != null) Text(caption!, style: captionStyle),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else
              Icon(
                Icons.edit_calendar_outlined,
                size: 20,
                color: colors.inkSecondary,
              ),
          ],
        ),
      ),
    );
  }
}

String _shortWeekday(DateTime d) =>
    const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d.weekday - 1];

/// Minimal mood shape so this widget stays free of database classes.
class MoodRow {
  const MoodRow({
    required this.id,
    required this.label,
    required this.colorHex,
  });

  final int id;
  final String label;
  final String colorHex;
}
