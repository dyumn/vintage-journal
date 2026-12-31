import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

/// One of the seven bottom-bar tools (plan §3.2-3).
enum EditorTool { textStyle, paper, lists, media, audio, timestamp, align }

const List<({EditorTool tool, IconData icon, String label})> editorTools = [
  (tool: EditorTool.textStyle, icon: Icons.format_shapes, label: 'Text style'),
  (tool: EditorTool.paper, icon: Icons.palette_outlined, label: 'Paper'),
  (tool: EditorTool.lists, icon: Icons.format_list_bulleted, label: 'Lists'),
  (tool: EditorTool.media, icon: Icons.add_photo_alternate_outlined, label: 'Media'),
  (tool: EditorTool.audio, icon: Icons.mic_none, label: 'Voice'),
  (tool: EditorTool.timestamp, icon: Icons.schedule, label: 'Timestamp'),
  (tool: EditorTool.align, icon: Icons.format_align_left, label: 'Indent / align'),
];

/// Seven equally spaced tools. On desktop (`>= 720 px`) the toolbar floats in
/// a compact pill capped to the editor folio width; on mobile it spans the
/// bottom edge.
class EditorToolbar extends StatelessWidget {
  const EditorToolbar({super.key, required this.onTool, this.busy = false});

  final ValueChanged<EditorTool> onTool;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final desktop =
        MediaQuery.sizeOf(context).width >= AppBreakpoint.expandedMin;
    final row = Row(
      children: [
        for (final t in editorTools)
          Expanded(
            child: IconButton(
              key: ValueKey('tool-${t.tool.name}'),
              tooltip: t.label,
              iconSize: 22,
              color: colors.inkSecondary,
              style: IconButton.styleFrom(
                foregroundColor: colors.inkSecondary,
                disabledForegroundColor:
                    colors.inkSecondary.withValues(alpha: 0.4),
              ),
              icon: Icon(t.icon),
              onPressed: busy ? null : () => onTool(t.tool),
            ),
          ),
      ],
    );
    if (desktop) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 14),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: DesktopPane.editorFolioMax),
            child: Container(
              key: const ValueKey('editor-toolbar'),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: colors.bgSurface,
                borderRadius: BorderRadius.circular(VintageRadii.pill),
                border: Border.all(color: colors.borderHairline),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: Theme.of(context).brightness == Brightness.dark
                          ? 0.36
                          : 0.09,
                    ),
                    blurRadius: 18,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: row,
            ),
          ),
        ),
      );
    }
    return Material(
      color: colors.bgCanvas,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
          child: row,
        ),
      ),
    );
  }
}
