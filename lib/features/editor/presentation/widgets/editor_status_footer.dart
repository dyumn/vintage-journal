import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/ui_text.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

/// Quiet save state shown in the editor status footer.
enum EditorSaveStatus { draft, saving, saved }

/// Quiet understated status footer inside the editor folio: live word count
/// and save state (`142 words · Saved` / `3 words · Draft`).
class EditorStatusFooter extends StatelessWidget {
  const EditorStatusFooter({
    super.key,
    required this.wordCount,
    required this.status,
  });

  final int wordCount;
  final EditorSaveStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final words = wordCount == 1 ? '1 word' : '$wordCount words';
    final stateLabel = switch (status) {
      EditorSaveStatus.draft => 'Draft',
      EditorSaveStatus.saving => 'Saving…',
      EditorSaveStatus.saved => 'Saved',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 2, 28, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$words · $stateLabel',
              key: const ValueKey('editor-status'),
              style: uiLabelStyle(
                context,
                size: 12,
                weight: FontWeight.w500,
                color: colors.inkSecondary,
                letterSpacing: 0.15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
