import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/ui_text.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_glass.dart';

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
    this.onTemplates,
    this.busy = false,
    this.canSave = true,
    this.notebookLabel,
    this.zenMode = false,
    this.onToggleZen,
  });

  final String title;
  final String? caption;
  final VoidCallback onBack;
  final VoidCallback onSave;
  final VoidCallback? onTemplates;
  final bool busy;
  final bool canSave;
  final String? notebookLabel;
  final bool zenMode;
  final VoidCallback? onToggleZen;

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
            style: uiLabelStyle(
              context,
              size: 12.5,
              weight: FontWeight.w500,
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
        if (onTemplates != null)
          IconButton(
            key: const ValueKey('editor-templates'),
            tooltip: 'Templates',
            visualDensity: VisualDensity.compact,
            icon: const Icon(LucideIcons.layoutTemplate, size: 20),
            onPressed: onTemplates,
          ),
        if (onToggleZen != null)
          IconButton(
            key: const ValueKey('editor-zen-toggle'),
            tooltip: 'Zen mode',
            visualDensity: VisualDensity.compact,
            icon: Icon(
              zenMode ? LucideIcons.minimize2 : LucideIcons.maximize2,
              size: 19,
            ),
            onPressed: onToggleZen,
          ),
        Padding(
          padding: const EdgeInsets.only(right: 14),
          child: FilledButton(
            key: const ValueKey('editor-save'),
            style: FilledButton.styleFrom(
              backgroundColor: colors.accentPrimary,
              foregroundColor: theme.colorScheme.onPrimary,
              disabledBackgroundColor: colors.accentPrimary.withValues(
                alpha: 0.45,
              ),
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              shape: const StadiumBorder(),
              textStyle: uiLabelStyle(
                context,
                size: 14,
                weight: FontWeight.w600,
                letterSpacing: 0.2,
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SafeArea(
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
            const FrostedFadeEdge(height: 14),
          ],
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
            Text(
              label,
              style: uiLabelStyle(
                context,
                size: 12.5,
                weight: FontWeight.w500,
                color: colors.inkPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
