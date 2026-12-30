import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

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
          return ShellShortcuts(
            shell: navigationShell,
            child: ColoredBox(
              color: colors.bgCanvas,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DesktopSpine(shell: navigationShell),
                  Expanded(child: navigationShell),
                ],
              ),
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
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
          bottomNavigationBar: AppBottomBar(shell: navigationShell),
        );
      },
    );
  }
}
