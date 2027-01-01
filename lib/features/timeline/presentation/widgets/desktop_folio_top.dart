import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/ui_text.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_label.dart';
import 'package:vintage_journal/core/theme/vintage_textures.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/date_labels.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/desktop_daily_prompt.dart';

/// Notebook label + subtle Search (Ctrl+K) button inside the center folio.
class DesktopFolioTopBar extends StatelessWidget {
  const DesktopFolioTopBar({
    super.key,
    required this.notebookName,
    required this.onSearch,
  });

  final String notebookName;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return Row(
      children: [
        Icon(Icons.menu_book_outlined, size: 18, color: colors.inkSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            notebookName,
            style: uiLabelStyle(
              context,
              size: 13.5,
              weight: FontWeight.w500,
              color: colors.inkSecondary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Tooltip(
          message: 'Search',
          child: TextButton.icon(
            key: const ValueKey('desktop-search'),
            onPressed: onSearch,
            style: TextButton.styleFrom(
              foregroundColor: colors.inkSecondary,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              visualDensity: VisualDensity.compact,
            ),
            icon: const Icon(Icons.search, size: 18),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Search',
                  style: uiLabelStyle(
                    context,
                    size: 13.5,
                    weight: FontWeight.w500,
                    color: colors.inkSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.bgElevated,
                    borderRadius: BorderRadius.circular(VintageRadii.pill),
                    border: Border.all(color: colors.borderHairline),
                  ),
                  child: Text(
                    'Ctrl+K',
                    style: uiLabelStyle(
                      context,
                      size: 11.5,
                      weight: FontWeight.w500,
                      color: colors.inkSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
/// Oversized antique serif date hero + sage `+ Write today's entry` pill.
class DesktopDateHero extends StatelessWidget {
  const DesktopDateHero({
    super.key,
    required this.today,
    required this.onWrite,
    required this.onTemplates,
    required this.onPrompt,
  });

  final DateTime today;
  final VoidCallback onWrite;
  final VoidCallback onTemplates;
  final ValueChanged<String> onPrompt;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 112),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${today.day}',
                key: const ValueKey('desktop-hero-day'),
                style: theme.textTheme.displayLarge?.copyWith(
                  fontSize: 92,
                  height: 0.88,
                  color: colors.inkPrimary,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        weekdayLongName(today),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colors.inkPrimary,
                          fontSize: 22,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${monthLongName(today)} ${today.year}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.inkSecondary,
                          letterSpacing: 0.9,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          DesktopDailyPrompt(onOpen: onPrompt),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton(
                key: const ValueKey('desktop-write-cta'),
                onPressed: onWrite,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.accentPrimary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 26,
                    vertical: 15,
                  ),
                  shape: const StadiumBorder(),
                  textStyle: uiLabelStyle(
                    context,
                    size: 14,
                    weight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
                child: const Text("+ Write today's entry"),
              ),
              OutlinedButton.icon(
                key: const ValueKey('desktop-templates'),
                onPressed: onTemplates,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.inkSecondary,
                  side: BorderSide(color: colors.borderHairline),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 15,
                  ),
                  shape: const StadiumBorder(),
                  textStyle: uiLabelStyle(
                    context,
                    size: 14,
                    weight: FontWeight.w500,
                    letterSpacing: 0.2,
                  ),
                ),
                icon: const Icon(LucideIcons.layoutTemplate, size: 16),
                label: const Text('Templates'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
/// Warm empty state when nothing has been written today.
class DesktopEmptyToday extends StatelessWidget {
  const DesktopEmptyToday({super.key, required this.onWrite});

  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        color: colors.bgElevated,
        borderRadius: BorderRadius.circular(VintageRadii.card),
        border: Border.all(color: colors.borderHairline),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 64),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Today’s page is still blank.',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'A few quiet lines are enough to keep the day.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: onWrite,
                  style: TextButton.styleFrom(
                    foregroundColor: colors.accentPrimary,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Begin a page'),
                ),
              ],
            ),
          ),
          Positioned(
            right: -4,
            bottom: -10,
            child: BotanicalIllustration(
              VintageIllustrations.ginkgo,
              width: 72,
              height: 72,
              opacity: 0.8,
              blendColor: colors.bgElevated,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small tracked section eyebrow inside the center folio.
class DesktopSectionLabel extends StatelessWidget {
  const DesktopSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: VintageLabel(
        text,
        style: TextStyle(color: VintageColors.of(context).inkSecondary),
      ),
    );
  }
}
