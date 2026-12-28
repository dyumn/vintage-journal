import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/book_cloth.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_label.dart';
import 'package:vintage_journal/core/theme/vintage_typography.dart';

/// Live specimen: an entry card, the book-cloth swatches and one sample line
/// per typography role, all rendered with the active theme and preset.
class ThemeSpecimen extends StatelessWidget {
  const ThemeSpecimen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    final preset = VintageTypography.of(context).preset;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const VintageLabel('Sunday'),
        const SizedBox(height: 4),
        Text('27 December', style: theme.textTheme.headlineLarge),
        Text(
          'A little of today. A little of forever.',
          style: theme.textTheme.bodyMedium?.copyWith(color: colors.inkSecondary),
        ),
        const SizedBox(height: 20),
        const _EntryCard(),
        const SizedBox(height: 32),
        const VintageLabel('Book cloth'),
        const SizedBox(height: 4),
        Text('Notebook covers, shared by both modes', style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final cloth in BookCloth.values)
              _ClothSwatch(cloth: cloth, monogramFamily: preset.displayFamily),
          ],
        ),
        const SizedBox(height: 32),
        const VintageLabel('Type roles'),
        const SizedBox(height: 14),
        _RoleSample(
          role: 'Display, covers, dates',
          family: preset.displayFamily,
          style: theme.textTheme.headlineSmall!,
        ),
        _RoleSample(
          role: 'Entry body',
          family: preset.bodyFamily,
          style: theme.textTheme.bodyLarge!,
        ),
        _RoleSample(
          role: 'Small labels, eyebrows',
          family: preset.labelFamily,
          style: theme.textTheme.labelMedium!,
          uppercase: preset.labelUppercase,
        ),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('A page, a pause', style: theme.textTheme.titleLarge),
            const SizedBox(height: 10),
            Text.rich(
              TextSpan(
                children: const [
                  TextSpan(text: 'Window light and '),
                  TextSpan(
                    text: 'a little time to read',
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                  TextSpan(text: '. I forgot the clock, '),
                  TextSpan(
                    text: 'one page at a time',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: '.'),
                ],
              ),
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Text(
              '27 December 2026 - Ordinary wonders',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.favorite, size: 20, color: colors.accentPrimary),
                const SizedBox(width: 16),
                Icon(
                  Icons.chat_bubble_outline,
                  size: 20,
                  color: colors.inkSecondary,
                ),
                const Spacer(),
                Icon(Icons.more_horiz, size: 20, color: colors.inkSecondary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ClothSwatch extends StatelessWidget {
  const _ClothSwatch({required this.cloth, required this.monogramFamily});

  final BookCloth cloth;
  final String monogramFamily;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 88,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: cloth.color,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: colors.borderHairline),
          ),
          child: Text(
            cloth.label[0],
            style: TextStyle(
              fontFamily: monogramFamily,
              fontSize: 30,
              color: cloth.imprint,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(cloth.label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _RoleSample extends StatelessWidget {
  const _RoleSample({
    required this.role,
    required this.family,
    required this.style,
    this.uppercase = false,
  });

  final String role;
  final String family;
  final TextStyle style;
  final bool uppercase;

  @override
  Widget build(BuildContext context) {
    const sample = 'Aa Bb Cc Dd 0123';
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VintageLabel(role),
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              text: uppercase ? sample.toUpperCase() : sample,
              children: [
                TextSpan(
                  text: '   $family',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            style: style,
          ),
        ],
      ),
    );
  }
}
