import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

/// Editor top bar: Back arrow, title + caption (date/time) and the sage Save
/// pill. On desktop (`>= 720 px`) it also shows Mood / Notebook pills and an
/// overflow menu, centered to the folio width.
class EditorTopBar extends StatelessWidget {
  const EditorTopBar({
    super.key,
    required this.title,
    required this.caption,
    required this.onBack,
    required this.onSave,
    this.busy = false,
    this.canSave = true,
    this.moodLabel,
    this.notebookLabel,
  });

  final String title;
  final String? caption;
  final VoidCallback onBack;
  final VoidCallback onSave;
  final bool busy;
  final bool canSave;
  final String? moodLabel;
  final String? notebookLabel;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    final desktop =
        MediaQuery.sizeOf(context).width >= AppBreakpoint.expandedMin;
    final heading = Column(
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
    );
    final content = Row(
      children: [
        IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: onBack,
        ),
        Expanded(child: heading),
        if (desktop) ...[
          if (moodLabel != null)
            _MetaPill(icon: Icons.mood_outlined, label: moodLabel!),
          if (notebookLabel != null)
            _MetaPill(icon: Icons.menu_book_outlined, label: notebookLabel!),
          PopupMenuButton<String>(
            key: const ValueKey('editor-overflow'),
            tooltip: 'More',
            icon: const Icon(Icons.more_horiz),
            onSelected: (_) {},
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'duplicate', child: Text('Duplicate page')),
            ],
          ),
        ],
        Padding(
          padding: const EdgeInsets.only(right: 14),
          child: FilledButton(
            key: const ValueKey('editor-save'),
            style: FilledButton.styleFrom(
              backgroundColor: colors.accentPrimary,
              foregroundColor: theme.colorScheme.onPrimary,
              disabledBackgroundColor:
                  colors.accentPrimary.withValues(alpha: 0.45),
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              shape: const StadiumBorder(),
              textStyle: theme.textTheme.labelLarge?.copyWith(
                letterSpacing: 0.5,
              ),
            ),
            onPressed: busy || !canSave ? null : onSave,
            child: Text(busy ? 'Saving…' : 'Save'),
          ),
        ),
      ],
    );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): onSave,
      },
      child: Material(
        color: colors.bgCanvas,
        child: SafeArea(
          bottom: false,
          child: desktop
              ? Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: DesktopPane.editorFolioMax,
                    ),
                    child: content,
                  ),
                )
              : content,
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: colors.bgElevated,
          borderRadius: BorderRadius.circular(VintageRadii.pill),
          border: Border.all(color: colors.borderHairline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: colors.inkSecondary),
            const SizedBox(width: 5),
            Text(label, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
