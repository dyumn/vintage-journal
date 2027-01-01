import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/shad_theme.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_label.dart';
import 'package:vintage_journal/core/theme/vintage_textures.dart';
import 'package:vintage_journal/features/timeline/application/timeline_providers.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/companion_rail_backfill.dart';

/// Right companion rail of the 3-pane desktop home (`>= 1100 px`).
class DesktopCompanionRail extends ConsumerWidget {
  const DesktopCompanionRail({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = VintageColors.of(context);
    final today = ref.watch(nowProvider);
    final entries = ref.watch(entriesProvider).asData?.value ?? const <Entry>[];
    final blankDays =
        ref.watch(blankDaysProvider).asData?.value ?? const <DateTime>[];
    final latest = entries.isEmpty ? null : entries.first;
    final onThisDay = entries.where((entry) {
      return entry.entryDate.year != today.year &&
          entry.entryDate.month == today.month &&
          entry.entryDate.day == today.day;
    }).toList();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bgCanvas,
        border: Border(left: BorderSide(color: colors.borderHairline)),
      ),
      child: SingleChildScrollView(
        key: const ValueKey('desktop-companion-rail'),
        padding: const EdgeInsets.fromLTRB(18, 24, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _MemoryCard(latest: latest),
            const SizedBox(height: 16),
            _QuoteCard(onThisDay: onThisDay),
            const SizedBox(height: 16),
            BackfillCard(days: blankDays),
          ],
        ),
      ),
    );
  }
}

class _MemoryCard extends StatelessWidget {
  const _MemoryCard({required this.latest});

  final Entry? latest;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    final entry = latest;
    return ShadCard(
      key: const ValueKey('desktop-memory-card'),
      padding: const EdgeInsets.all(12),
      backgroundColor: colors.bgSurface,
      radius: BorderRadius.circular(VintageRadii.card),
      border: vintageCardBorder(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            key: const ValueKey('quiet-moment-frame'),
            borderRadius: BorderRadius.circular(VintageRadii.card),
            child: Container(
              height: 168,
              decoration: BoxDecoration(
                color: colors.bgElevated,
                border: Border.all(color: colors.borderHairline),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeOutCubic,
                    child: Transform.scale(
                      key: ValueKey(
                        theme.brightness == Brightness.dark
                            ? 'quiet-moment-scale-dark'
                            : 'quiet-moment-scale-light',
                      ),
                      scale: 1.16,
                      child: SizedBox.expand(
                        child: Image.asset(
                          theme.brightness == Brightness.dark
                              ? VintageIllustrations.quietMomentDark
                              : VintageIllustrations.quietMomentLight,
                          key: ValueKey(
                            theme.brightness == Brightness.dark
                                ? 'quiet-moment-dark'
                                : 'quiet-moment-light',
                          ),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Center(
                            child: Icon(
                              Icons.local_cafe_outlined,
                              size: 38,
                              color: colors.inkSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      color: colors.bgSurface.withValues(alpha: 0.78),
                      child: Text(
                        'A quiet moment',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.inkSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            entry == null
                ? 'TODAY — A page waiting to be written'
                : 'TODAY — ${entry.title.trim().isEmpty ? 'Untitled page' : entry.title}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.inkPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.onThisDay});

  final List<Entry> onThisDay;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    final italic = theme.textTheme.titleMedium?.copyWith(
      fontStyle: FontStyle.italic,
      color: colors.inkPrimary,
      height: 1.45,
    );
    final memory = onThisDay.isEmpty ? null : onThisDay.first;
    return ShadCard(
      key: const ValueKey('desktop-quote-card'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      backgroundColor: colors.bgSurface,
      radius: BorderRadius.circular(VintageRadii.card),
      border: vintageCardBorder(colors),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -16,
            right: 14,
            child: VNotchBookmarkRibbon(
              key: const ValueKey('on-this-day-ribbon'),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.format_quote, color: colors.accentPrimary, size: 22),
              const SizedBox(height: 8),
              if (memory != null) ...[
                const VintageLabel('On this day'),
                const SizedBox(height: 6),
                Text(
                  '“${memory.title.trim().isEmpty ? 'A page from another year' : memory.title}”',
                  textAlign: TextAlign.center,
                  style: italic,
                ),
                if (memory.bodyPlain.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    memory.bodyPlain.trim(),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.inkSecondary,
                    ),
                  ),
                ],
              ] else
                Text(
                  '“The days you notice are the days you keep.”',
                  textAlign: TextAlign.center,
                  style: italic,
                ),
              const SizedBox(height: 8),
              Icon(Icons.format_quote, color: colors.accentPrimary, size: 22),
            ],
          ),
        ],
      ),
    );
  }
}
