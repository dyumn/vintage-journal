import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/editor_date_header.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/picker_layout.dart';

/// Compact mood picker for desktop (`>= 720 px`). Returns a record wrapping
/// the chosen id so a `null` id can mean "clear mood" while the outer null
/// still means the picker was dismissed.
Future<({int? moodId})?> showMoodPicker(
  BuildContext context, {
  required List<MoodRow> moods,
  required int? selectedId,
}) {
  return showCompactPicker<({int? moodId})>(
    context,
    builder: (context) => SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PickerTitle('Mood'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final mood in moods)
                  _MoodChoice(
                    key: ValueKey('mood-${mood.id}'),
                    mood: mood,
                    selected: mood.id == selectedId,
                    onTap: () => Navigator.pop(context, (moodId: mood.id)),
                  ),
              ],
            ),
          ),
          if (selectedId != null) ...[
            const PickerDivider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
              child: TextButton.icon(
                key: const ValueKey('mood-clear'),
                onPressed: () => Navigator.pop(context, (moodId: null)),
                icon: const Icon(Icons.close, size: 16),
                label: const Text('Clear mood'),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

/// Desktop header trigger that replaces the inline mobile mood strip.
class MoodTriggerPill extends StatelessWidget {
  const MoodTriggerPill({
    super.key,
    required this.mood,
    required this.onTap,
  });

  final MoodRow? mood;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    final selected = mood;
    final tint = selected == null
        ? colors.inkSecondary
        : (_parse(selected.colorHex) ?? colors.accentPrimary);
    return Material(
      color: colors.bgElevated,
      shape: StadiumBorder(side: BorderSide(color: colors.borderHairline)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('pill-mood'),
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected == null
                      ? Colors.transparent
                      : Color.alphaBlend(
                          tint.withValues(alpha: 0.72),
                          colors.bgSurface,
                        ),
                  border: Border.all(
                    color: selected == null
                        ? colors.inkSecondary
                        : colors.accentPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                selected?.label ?? 'Mood',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.inkPrimary,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.expand_more, size: 16, color: colors.inkSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoodChoice extends StatelessWidget {
  const _MoodChoice({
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
    final theme = Theme.of(context);
    final tint = _parse(mood.colorHex) ?? colors.accentPrimary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 68,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? Color.alphaBlend(tint.withValues(alpha: 0.30), colors.bgSurface)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? colors.accentPrimary : colors.borderHairline,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color.alphaBlend(
                  tint.withValues(alpha: 0.72),
                  colors.bgSurface,
                ),
              ),
              child: Icon(
                Icons.sentiment_satisfied_alt_outlined,
                size: 18,
                color: colors.inkPrimary.withValues(alpha: 0.72),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              mood.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.inkPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color? _parse(String hex) {
  var h = hex.replaceFirst('#', '');
  if (h.length == 6) h = 'FF$h';
  final value = int.tryParse(h, radix: 16);
  return value == null ? null : Color(value);
}
