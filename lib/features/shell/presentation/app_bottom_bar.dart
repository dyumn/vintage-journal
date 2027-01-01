import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/theme/ui_text.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

import 'shell_destinations.dart';

/// Mobile (< 720 px): five slots — Diary, Calendar, raised center `+`,
/// Review, Profile. The `+` is the Scaffold's docked FAB, so it straddles
/// the notch in this bar.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return BottomAppBar(
      padding: EdgeInsets.zero,
      color: colors.bgSurface,
      elevation: 0,
      notchMargin: 6,
      shape: const CircularNotchedRectangle(),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.borderHairline)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                for (var index = 0; index < shellDestinations.length; index++) ...[
                  // Center slot: left free for the raised `+` button.
                  if (index == 2) const Expanded(child: SizedBox.shrink()),
                  Expanded(
                    child: _BottomSlot(shell: shell, index: index),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomSlot extends StatelessWidget {
  const _BottomSlot({required this.shell, required this.index});

  final StatefulNavigationShell shell;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final destination = shellDestinations[index];
    final selected = shell.currentIndex == index;
    final color = selected ? colors.accentPrimary : colors.inkSecondary;
    return InkWell(
      onTap: () => shell.goBranch(index, initialLocation: selected),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(selected ? destination.selectedIcon : destination.icon, color: color),
          const SizedBox(height: 2),
          Text(
            destination.label,
            style: uiLabelStyle(
              context,
              size: 11.5,
              weight: selected ? FontWeight.w600 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
