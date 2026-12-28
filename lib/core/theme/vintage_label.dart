import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/vintage_typography.dart';

/// Eyebrow / small label set in the preset's label face, honouring presets
/// that call for upper-case tracked labels.
class VintageLabel extends StatelessWidget {
  const VintageLabel(this.text, {super.key, this.style});

  /// Label text in normal case; upper case is applied per preset.
  final String text;

  /// Merged over the theme's labelMedium style.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final preset = VintageTypography.of(context).preset;
    final base = Theme.of(context).textTheme.labelMedium!;
    return Text(
      preset.labelUppercase ? text.toUpperCase() : text,
      style: base.merge(style),
    );
  }
}
