import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';

import 'app_bottom_bar.dart';
import 'app_rail.dart';
import 'shell_shortcuts.dart';

/// Adaptive navigation shell (plan §3.1). Below [AppBreakpoint.expandedMin]
/// it is a five-slot bottom bar with a raised center `+`; from that width up
/// it is a left rail with `+ New Entry` and the desktop shortcuts.
class AdaptiveShell extends StatelessWidget {
  const AdaptiveShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= AppBreakpoint.expandedMin;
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
