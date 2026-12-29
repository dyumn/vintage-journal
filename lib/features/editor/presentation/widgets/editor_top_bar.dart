import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

/// Editor top bar: Back arrow, caption (`New entry · For today`) and the sage
/// Save pill. [busy] disables Save while a write is in flight.
class EditorTopBar extends StatelessWidget {
  const EditorTopBar({
    super.key,
    required this.title,
    required this.caption,
    required this.onBack,
    required this.onSave,
    this.busy = false,
    this.canSave = true,
  });

  final String title;
  final String? caption;
  final VoidCallback onBack;
  final VoidCallback onSave;
  final bool busy;
  final bool canSave;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): onSave,
      },
      child: Material(
        color: colors.bgCanvas,
        child: SafeArea(
          bottom: false,
          child: Row(
            children: [
              IconButton(
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back),
                onPressed: onBack,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    if (caption != null)
                      Text(
                        caption!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.inkSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilledButton(
                  key: const ValueKey('editor-save'),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.accentPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: busy || !canSave ? null : onSave,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(busy ? 'Saving…' : 'Save'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
