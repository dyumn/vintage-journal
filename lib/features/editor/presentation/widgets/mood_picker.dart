import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/mood_symbols.dart';
import 'package:vintage_journal/core/theme/ui_text.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/widgets/tactile_motion.dart';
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
  const MoodTriggerPill({super.key, required this.mood, required this.onTap});

  final MoodRow? mood;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final selected = mood;
    final tint = selected == null
        ? colors.inkSecondary
        : (_parse(selected.colorHex) ?? moodPastelTint(selected.label));
    return Material(
      color: selected == null
          ? colors.bgElevated
          : Color.alphaBlend(tint.withValues(alpha: 0.34), colors.bgElevated),
      shape: StadiumBorder(
        side: BorderSide(
          color: selected == null
              ? colors.borderHairline
              : tint.withValues(alpha: 0.6),
        ),
      ),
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
              Icon(
                selected == null
                    ? Icons.mood_outlined
                    : moodSymbolForLabel(selected.label),
                size: 15,
                color: selected == null
                    ? colors.inkSecondary
                    : colors.inkPrimary.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 7),
              Text(
                selected?.label ?? 'Mood',
                style: uiLabelStyle(
                  context,
                  size: 13,
                  weight: FontWeight.w600,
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
    final tint = _parse(mood.colorHex) ?? moodPastelTint(mood.label);
    return HoverLift(
      lift: 0,
      builder: (context, hovered) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          width: 68,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Color.alphaBlend(
              tint.withValues(alpha: selected || hovered ? 0.34 : 0.16),
              colors.bgSurface,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? colors.accentPrimary
                  : hovered
                  ? tint.withValues(alpha: 0.7)
                  : colors.borderHairline,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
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
                      moodSymbolForLabel(mood.label),
                      size: 17,
                      color: colors.inkPrimary.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    mood.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: uiLabelStyle(
                      context,
                      size: 11.5,
                      weight: FontWeight.w600,
                      color: colors.inkPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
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
