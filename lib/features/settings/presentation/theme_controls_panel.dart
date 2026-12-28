import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';
import 'package:vintage_journal/core/theme/theme_settings.dart';
import 'package:vintage_journal/core/theme/vintage_label.dart';

/// Live Light/Dark and font-preset controls for the Phase 0 preview.
class ThemeControlsPanel extends ConsumerWidget {
  const ThemeControlsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(themeSettingsProvider);
    final notifier = ref.read(themeSettingsProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Vintage Journal', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text('Theme and typography preview', style: theme.textTheme.bodySmall),
        const SizedBox(height: 28),
        const VintageLabel('Appearance'),
        const SizedBox(height: 8),
        SegmentedButton<Brightness>(
          segments: const [
            ButtonSegment(
              value: Brightness.light,
              label: Text('Light'),
              icon: Icon(Icons.light_mode_outlined),
            ),
            ButtonSegment(
              value: Brightness.dark,
              label: Text('Dark'),
              icon: Icon(Icons.dark_mode_outlined),
            ),
          ],
          selected: {settings.brightness},
          onSelectionChanged: (selection) =>
              notifier.setBrightness(selection.first),
        ),
        const SizedBox(height: 28),
        const VintageLabel('Font preset'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in FontPreset.values)
              ChoiceChip(
                // Each option is set in its own display face.
                label: Text(
                  preset.label,
                  style: TextStyle(fontFamily: preset.displayFamily),
                ),
                selected: preset == settings.fontPreset,
                onSelected: (_) => notifier.setFontPreset(preset),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Display  ${settings.fontPreset.displayFamily}',
            style: theme.textTheme.bodySmall),
        Text('Body  ${settings.fontPreset.bodyFamily}',
            style: theme.textTheme.bodySmall),
        Text('Labels  ${settings.fontPreset.labelFamily}',
            style: theme.textTheme.bodySmall),
      ],
    );
  }
}
