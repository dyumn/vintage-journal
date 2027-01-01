import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/ui_text.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/domain/editor_options.dart';

/// Small label shown above the pill row.
class MetadataStrip extends StatelessWidget {
  const MetadataStrip({
    super.key,
    this.moodControl,
    required this.weatherCode,
    required this.tagNames,
    required this.notebookName,
    required this.location,
    required this.onWeather,
    required this.onTags,
    required this.onNotebook,
    required this.onLocation,
  });

  final Widget? moodControl;
  final String? weatherCode;
  final List<String> tagNames;
  final String? notebookName;
  final String? location;
  final VoidCallback onWeather;
  final VoidCallback onTags;
  final VoidCallback onNotebook;
  final VoidCallback onLocation;

  @override
  Widget build(BuildContext context) {
    final weather = Weather.byCode(weatherCode);
    final tags = tagNames.isEmpty ? null : tagNames.join(', ');
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ?moodControl,
        _Pill(
          key: const ValueKey('pill-weather'),
          icon: weather?.icon ?? Icons.wb_cloudy_outlined,
          text: weather?.label ?? 'Weather',
          onTap: onWeather,
        ),
        _Pill(
          key: const ValueKey('pill-tags'),
          icon: Icons.tag,
          text: tags ?? 'Tags',
          onTap: onTags,
        ),
        _Pill(
          key: const ValueKey('pill-notebook'),
          icon: Icons.menu_book_outlined,
          text: notebookName ?? 'Notebook',
          onTap: onNotebook,
        ),
        _Pill(
          key: const ValueKey('pill-location'),
          icon: Icons.place_outlined,
          text: location ?? 'Add location',
          onTap: onLocation,
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
  });

  final IconData icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return Material(
      color: colors.bgElevated,
      shape: StadiumBorder(side: BorderSide(color: colors.borderHairline)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 7, 14, 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: colors.accentPrimary),
              const SizedBox(width: 6),
              Text(
                text,
                style: uiLabelStyle(
                  context,
                  size: 13,
                  weight: FontWeight.w500,
                  color: colors.inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
