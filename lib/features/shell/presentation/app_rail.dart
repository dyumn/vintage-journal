import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

import 'shell_destinations.dart';

/// Desktop (>= 720 px): left rail with `+ New Entry` on top and the four
/// primary views below.
class AppRail extends StatelessWidget {
  const AppRail({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return NavigationRail(
      backgroundColor: colors.bgElevated,
      minWidth: 136,
      labelType: NavigationRailLabelType.all,
      selectedIndex: shell.currentIndex,
      onDestinationSelected: (index) =>
          shell.goBranch(index, initialLocation: index == shell.currentIndex),
      leading: const Padding(
        padding: EdgeInsets.fromLTRB(12, 20, 12, 24),
        child: NewEntryButton(extended: true),
      ),
      destinations: [
        for (final destination in shellDestinations)
          NavigationRailDestination(
            icon: Icon(destination.icon),
            selectedIcon: Icon(destination.selectedIcon),
            label: Text(destination.label),
          ),
      ],
    );
  }
}

/// The `+ New Entry` action: an extended button in the desktop rail, a
/// circular FAB in the mobile bar.
class NewEntryButton extends StatelessWidget {
  const NewEntryButton({super.key, this.extended = false});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    void open() => context.push(AppRoutes.entryNew);
    if (extended) {
      return FilledButton.icon(
        onPressed: open,
        icon: const Icon(Icons.add, size: 18),
        label: const Text('New Entry'),
      );
    }
    return FloatingActionButton(
      onPressed: open,
      elevation: 2,
      backgroundColor: colors.accentPrimary,
      foregroundColor: Theme.of(context).colorScheme.onPrimary,
      child: const Icon(Icons.add),
    );
  }
}
