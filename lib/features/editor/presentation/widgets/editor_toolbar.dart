import 'package:flutter/material.dart';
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

/// Bottom bar with exactly seven equally spaced tools.
class EditorToolbar extends StatelessWidget {
  const EditorToolbar({super.key, required this.onTool, this.busy = false});

  final ValueChanged<EditorTool> onTool;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return Material(
      color: colors.bgCanvas,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
          child: Row(
            children: [
              for (final t in editorTools)
                Expanded(
                  child: IconButton(
                    key: ValueKey('tool-${t.tool.name}'),
                    tooltip: t.label,
                    iconSize: 24,
                    icon: Icon(t.icon),
                    onPressed: busy ? null : () => onTool(t.tool),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
