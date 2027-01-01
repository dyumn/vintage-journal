import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/theme_settings.dart';

const List<LogicalKeyboardKey> _tabKeys = [
  LogicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4,
];

final Set<LogicalKeyboardKey> _controls = {
  LogicalKeyboardKey.controlLeft,
  LogicalKeyboardKey.controlRight,
};

final Set<LogicalKeyboardKey> _shifts = {
  LogicalKeyboardKey.shiftLeft,
  LogicalKeyboardKey.shiftRight,
};

/// Desktop keyboard shortcuts (plan §3.1): Ctrl+N new entry, Ctrl+K search,
/// Ctrl+Shift+D Light/Dark, Ctrl+1..4 primary views. Listens on the hardware
/// keyboard, so the keys work no matter which widget holds focus.
class ShellShortcuts extends ConsumerStatefulWidget {
  const ShellShortcuts({super.key, required this.shell, required this.child});

  final StatefulNavigationShell shell;
  final Widget child;

  @override
  ConsumerState<ShellShortcuts> createState() => _ShellShortcutsState();
}

class _ShellShortcutsState extends ConsumerState<ShellShortcuts> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final pressed = HardwareKeyboard.instance.logicalKeysPressed;
    if (!pressed.any(_controls.contains)) return false;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.keyD && pressed.any(_shifts.contains)) {
      final settings = ref.read(themeSettingsProvider);
      ref
          .read(themeSettingsProvider.notifier)
          .setBrightness(
            settings.brightness == Brightness.dark
                ? Brightness.light
                : Brightness.dark,
          );
      return true;
    }
    if (key == LogicalKeyboardKey.keyN) {
      context.push(AppRoutes.entryNew);
      return true;
    }
    if (key == LogicalKeyboardKey.keyK) {
      context.push(AppRoutes.search);
      return true;
    }
    final tabIndex = _tabKeys.indexOf(key);
    if (tabIndex != -1) {
      widget.shell.goBranch(
        tabIndex,
        initialLocation: tabIndex == widget.shell.currentIndex,
      );
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
