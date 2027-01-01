import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/mood_symbols.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/editor_date_header.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/mood_picker.dart';

/// The single Mood control inside the editor folio. Shows a compact inline
/// 8-symbol row while no mood is chosen, then collapses to a clickable pastel
/// pill that re-opens the mood picker.
class EditorMoodControl extends StatelessWidget {
  const EditorMoodControl({
    super.key,
    required this.moods,
    required this.selectedId,
    required this.onSelect,
  });

  final List<MoodRow> moods;
  final int? selectedId;
  final ValueChanged<int?> onSelect;

  Future<void> _openPicker(BuildContext context) async {
    final picked = await showMoodPicker(
      context,
      moods: moods,
      selectedId: selectedId,
    );
    if (picked != null) onSelect(picked.moodId);
  }

  @override
  Widget build(BuildContext context) {
    if (moods.isEmpty) return const SizedBox.shrink();
    MoodRow? selected;
    for (final mood in moods) {
      if (mood.id == selectedId) {
        selected = mood;
        break;
      }
    }
    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      alignment: Alignment.centerLeft,
      child: selected == null
          ? _InlineMoodRow(
              moods: moods,
              onSelect: (id) => onSelect(id),
              onOpenPicker: () => _openPicker(context),
            )
          : Align(
              alignment: Alignment.centerLeft,
              child: MoodTriggerPill(
                mood: selected,
                onTap: () => _openPicker(context),
              ),
            ),
    );
  }
}

class _InlineMoodRow extends StatelessWidget {
  const _InlineMoodRow({
    required this.moods,
    required this.onSelect,
    required this.onOpenPicker,
  });

  final List<MoodRow> moods;
  final ValueChanged<int> onSelect;
  final VoidCallback onOpenPicker;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return Row(
      key: const ValueKey('editor-mood-inline'),
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final mood in moods)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Tooltip(
              message: mood.label,
              child: InkWell(
                key: ValueKey('editor-inline-mood-${mood.id}'),
                customBorder: const CircleBorder(),
                onTap: () => onSelect(mood.id),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.alphaBlend(
                      _parse(mood.colorHex).withValues(alpha: 0.62),
                      colors.bgSurface,
                    ),
                    border: Border.all(
                      color: _parse(
                        mood.colorHex,
                      ).withValues(alpha: 0.72),
                    ),
                  ),
                  child: Icon(
                    moodSymbolForLabel(mood.label),
                    size: 15,
                    color: colors.inkPrimary.withValues(alpha: 0.88),
                  ),
                ),
              ),
            ),
          ),
        Tooltip(
          message: 'More moods',
          child: InkWell(
            key: const ValueKey('pill-mood'),
            customBorder: const CircleBorder(),
            onTap: onOpenPicker,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.bgElevated,
                border: Border.all(color: colors.borderHairline),
              ),
              child: Icon(
                Icons.expand_more,
                size: 16,
                color: colors.inkSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Color _parse(String hex) {
  var h = hex.replaceFirst('#', '');
  if (h.length == 6) h = 'FF$h';
  return Color(int.parse(h, radix: 16));
}
