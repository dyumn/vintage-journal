import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_glass.dart';
import 'package:vintage_journal/core/theme/vintage_textures.dart';

import 'app_bottom_bar.dart';
import 'app_rail.dart';
import 'desktop_spine.dart';
import 'shell_shortcuts.dart';

/// Adaptive navigation shell (plan §3.1 and Phase 3.5).
/// - `< 720 px`: five-slot bottom bar with a raised center `+`.
/// - `720–1099 px`: compact navigation rail with `+ New Entry`.
/// - `>= 1100 px`: three-pane desktop layout with the cloth spine on the left
///   (the Diary route renders the centered folio + companion rail).
class AdaptiveShell extends StatelessWidget {
  const AdaptiveShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final colors = VintageColors.of(context);
        if (width >= AppBreakpoint.desktopMin) {
          final tabbed = _TabFade(
            index: navigationShell.currentIndex,
            child: navigationShell,
          );
          return ShellShortcuts(
            shell: navigationShell,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: colors.bgCanvas),
                const Positioned.fill(child: PaperGrainOverlay()),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DesktopSpine(shell: navigationShell),
                    Expanded(child: tabbed),
                  ],
                ),
              ],
            ),
          );
        }
        final wide = width >= AppBreakpoint.expandedMin;
        if (wide) {
          return ShellShortcuts(
            shell: navigationShell,
            child: Row(
              children: [
                AppRail(shell: navigationShell),
                const VerticalDivider(width: 1, thickness: 1),
                Expanded(child: navigationShell),
              ],
            ),
          );
        }
        return Scaffold(
          body: navigationShell,
          floatingActionButton: const NewEntryButton(),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          bottomNavigationBar: VintageGlassSurface(
            borderRadius: BorderRadius.zero,
            border: Border(
              top: BorderSide(color: colors.borderHairline),
            ),
            shadows: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: Theme.of(context).brightness == Brightness.dark
                      ? 0.32
                      : 0.08,
                ),
                blurRadius: 18,
                offset: const Offset(0, -4),
              ),
            ],
            child: AppBottomBar(shell: navigationShell),
          ),
        );
      },
    );
  }
}

/// 180ms ease-out fade whenever the main desktop tab changes.
class _TabFade extends StatefulWidget {
  const _TabFade({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_TabFade> createState() => _TabFadeState();
}

class _TabFadeState extends State<_TabFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    value: 1,
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void didUpdateWidget(covariant _TabFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _opacity, child: widget.child);
  }
}
