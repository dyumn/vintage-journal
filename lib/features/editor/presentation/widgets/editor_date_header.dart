import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/application/quill_text.dart';

const List<String> _weekdays = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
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

/// Horizontal strip of circular mood swatches from `MoodRepository`.
/// Tapping the selected mood clears it.
class MoodSelector extends StatelessWidget {
  const MoodSelector({
    super.key,
    required this.moods,
    required this.selectedId,
    required this.onSelect,
  });

  final List<MoodRow> moods;
  final int? selectedId;
  final ValueChanged<int?> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Mood', style: theme.textTheme.labelMedium),
        const SizedBox(height: 6),
        SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: moods.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final m = moods[i];
              final selected = m.id == selectedId;
              return _MoodCircle(
                key: ValueKey('mood-${m.id}'),
                mood: m,
                selected: selected,
                onTap: () => onSelect(selected ? null : m.id),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Minimal mood shape so this widget stays free of database classes.
class MoodRow {
  const MoodRow({required this.id, required this.label, required this.colorHex});

  final int id;
  final String label;
  final String colorHex;
}

class _MoodCircle extends StatelessWidget {
  const _MoodCircle({
    super.key,
    required this.mood,
    required this.selected,
    required this.onTap,
  });

  final MoodRow mood;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return Tooltip(
      message: mood.label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _parse(mood.colorHex),
                border: Border.all(
                  color: selected ? colors.accentPrimary : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              mood.label,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}

Color _parse(String hex) {
  var h = hex.replaceFirst('#', '');
  if (h.length == 6) h = 'FF$h';
  return Color(int.parse(h, radix: 16));
}
