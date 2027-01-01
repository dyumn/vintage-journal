import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/theme_settings.dart';
import 'package:vintage_journal/core/theme/ui_text.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_glass.dart';
import 'package:vintage_journal/features/shell/presentation/shell_destinations.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/date_labels.dart';

/// Tappable spine navigation item with a quiet 150ms hover highlight.
class SpineNavItem extends StatefulWidget {
  const SpineNavItem({
    super.key,
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final ShellDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<SpineNavItem> createState() => _SpineNavItemState();
}

class _SpineNavItemState extends State<SpineNavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final ink = colors.onSpine;
    final selected = widget.selected;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          key: ValueKey('spine-nav-${widget.destination.label}'),
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: VintageGlassSurface(
            borderRadius: BorderRadius.circular(VintageRadii.pill),
            blur: 14,
            tint: ink,
            opacity: selected
                ? 0.16
                : _hovered
                ? 0.10
                : 0.0,
            duration: const Duration(milliseconds: 150),
            border: Border.all(
              color: selected
                  ? ink.withValues(alpha: 0.22)
                  : _hovered
                  ? ink.withValues(alpha: 0.18)
                  : Colors.transparent,
            ),
            shadows: const [],
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              children: [
                Icon(
                  selected
                      ? widget.destination.selectedIcon
                      : widget.destination.icon,
                  size: 19,
                  color: selected ? ink : ink.withValues(alpha: 0.72),
                ),
                const SizedBox(width: 10),
                Text(
                  widget.destination.label,
                  style: uiLabelStyle(
                    context,
                    size: 14,
                    weight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? ink : ink.withValues(alpha: 0.86),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Light / Dark mode toggle on the cloth spine.
class SpineThemeToggle extends ConsumerWidget {
  const SpineThemeToggle({super.key, required this.ink});

  final Color ink;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = ref.watch(themeSettingsProvider).brightness;
    final dark = brightness == Brightness.dark;
    return InkWell(
      key: const ValueKey('spine-theme-toggle'),
      borderRadius: BorderRadius.circular(VintageRadii.pill),
      onTap: () => ref
          .read(themeSettingsProvider.notifier)
          .setBrightness(dark ? Brightness.light : Brightness.dark),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            Icon(
              dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              size: 18,
              color: ink.withValues(alpha: 0.82),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                dark ? 'Light mode' : 'Dark mode',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: uiLabelStyle(
                  context,
                  size: 13,
                  weight: FontWeight.w500,
                  color: ink.withValues(alpha: 0.86),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dotted month jumper row on the spine.
class SpineMonthRow extends StatefulWidget {
  const SpineMonthRow({
    super.key,
    required this.month,
    required this.hasEntries,
    required this.selected,
    required this.ink,
    required this.muted,
    required this.onTap,
  });

  final int month;
  final bool hasEntries;
  final bool selected;
  final Color ink;
  final Color muted;
  final VoidCallback onTap;

  @override
  State<SpineMonthRow> createState() => _SpineMonthRowState();
}

class _SpineMonthRowState extends State<SpineMonthRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final label = monthShort(DateTime(2020, widget.month));
    final ink = widget.ink;
    final selected = widget.selected;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        key: ValueKey('spine-month-${widget.month}'),
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 1.5),
          decoration: BoxDecoration(
            color: selected
                ? ink.withValues(alpha: 0.14)
                : _hovered
                ? ink.withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(VintageRadii.pill),
          ),
          child: Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.hasEntries
                      ? ink.withValues(alpha: 0.85)
                      : Colors.transparent,
                  border: Border.all(
                    color: widget.hasEntries
                        ? ink.withValues(alpha: 0.85)
                        : widget.muted.withValues(alpha: 0.5),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Text(
                label,
                style: uiLabelStyle(
                  context,
                  size: 12.5,
                  weight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? ink : ink.withValues(alpha: 0.82),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
