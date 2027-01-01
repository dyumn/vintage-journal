import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/mood_symbols.dart';
import 'package:vintage_journal/core/theme/ui_text.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/application/editor_args.dart';
import 'package:vintage_journal/features/timeline/application/timeline_providers.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/mood_badge.dart';

/// Compact mobile Today Mood Check-in card with a single horizontal row of
/// pastel symbolic mood pills.
class MobileMoodCheckin extends ConsumerWidget {
  const MobileMoodCheckin({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    final dark = theme.brightness == Brightness.dark;
    final moods = ref.watch(moodsProvider).asData?.value ?? const <Mood>[];
    if (moods.isEmpty) return const SizedBox.shrink();

    return Container(
      key: const ValueKey('mobile-mood-checkin'),
      margin: const EdgeInsets.fromLTRB(20, 6, 20, 8),
      padding: const EdgeInsets.fromLTRB(16, 14, 0, 14),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          colors.accentPrimary.withValues(alpha: dark ? 0.05 : 0.025),
          colors.bgSurface,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.20 : 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Text(
              'How are you feeling?',
              style: theme.textTheme.titleSmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: colors.inkPrimary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView.separated(
              key: const ValueKey('mobile-mood-strip'),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              cacheExtent: 1000,
              padding: const EdgeInsets.only(right: 16),
              itemCount: moods.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final mood = moods[index];
                return _MobileMoodPill(
                  key: ValueKey('mood-pill-${mood.id}'),
                  mood: mood,
                  onTap: () => context.push(
                    AppRoutes.entryNew,
                    extra: EditorArgs(moodId: mood.id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileMoodPill extends StatelessWidget {
  const _MobileMoodPill({super.key, required this.mood, required this.onTap});

  final Mood mood;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final tint = parseHexColor(mood.colorHex) ?? moodPastelTint(mood.label);
    return Material(
      color: Color.alphaBlend(tint.withValues(alpha: 0.50), colors.bgSurface),
      shape: StadiumBorder(
        side: BorderSide(color: tint.withValues(alpha: 0.55)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                moodSymbolForLabel(mood.label),
                size: 15,
                color: colors.inkPrimary,
              ),
              const SizedBox(width: 6),
              Text(
                mood.label,
                style: uiLabelStyle(
                  context,
                  size: 13,
                  weight: FontWeight.w600,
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
