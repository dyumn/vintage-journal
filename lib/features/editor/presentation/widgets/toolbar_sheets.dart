import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' show Attribute, QuillController;
import 'package:vintage_journal/features/editor/application/editor_colors.dart';
import 'package:vintage_journal/features/editor/domain/editor_options.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/picker_layout.dart';

/// Formatting pickers driven by the 7-tool toolbar. Each helper formats the
/// current selection (block attributes apply to the whole line). On desktop
/// (`>= 720 px`) the pickers open as compact centered dialogs instead of
/// full-width sheets.

bool _isToggled(QuillController c, Attribute attribute) =>
    c.getSelectionStyle().attributes[attribute.key]?.value != null;

void _toggle(QuillController c, Attribute attribute) {
  final index = c.selection.baseOffset;
  final length = (c.selection.extentOffset - index).abs();
  c.formatText(
    index,
    length,
    _isToggled(c, attribute) ? Attribute.clone(attribute, null) : attribute,
  );
}

/// Paper Background tint picker.
Future<PaperTint?> showPaperSheet(BuildContext context, String selectedKey) {
  return showCompactPicker<PaperTint>(
    context,
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PickerTitle('Paper background'),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final tint in PaperTint.all)
                  ListTile(
                    key: ValueKey('paper-${tint.key}'),
                    leading: CircleAvatar(backgroundColor: tint.color, radius: 14),
                    title: Text(tint.label),
                    trailing: tint.key == selectedKey
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () => Navigator.pop(context, tint),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Text Style (`A`): bold / italic / underline / size / color / highlight.
Future<void> showTextStyleSheet(BuildContext context, QuillController c) {
  return showCompactPicker<void>(
    context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PickerTitle('Text style'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _toggleIcon(c, Attribute.bold, Icons.format_bold, 'Bold',
                          () => setState(() {})),
                      _toggleIcon(
                          c, Attribute.italic, Icons.format_italic, 'Italic',
                          () => setState(() {})),
                      _toggleIcon(c, Attribute.underline,
                          Icons.format_underline, 'Underline',
                          () => setState(() {})),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final (value, label) in const [
                        ('small', 'Small'),
                        (null, 'Normal'),
                        ('large', 'Large'),
                        ('huge', 'Huge'),
                      ])
                        ChoiceChip(
                          key: ValueKey('size-${value ?? 'normal'}'),
                          label: Text(label),
                          selected: c.getSelectionStyle().attributes['size']?.value ==
                              value,
                          onSelected: (_) {
                            _toggle(c, Attribute.clone(Attribute.size, value));
                            setState(() {});
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _swatchRow(context, 'Color', Attribute.color, const [
                    Color(0xFF000000), Color(0xFF4E6E5D), Color(0xFF8B3A3A),
                    Color(0xFF2F4858), Color(0xFF7A5C1E), Color(0xFF6B4C9A),
                  ], c, () => setState(() {}), 'color'),
                  const SizedBox(height: 12),
                  _swatchRow(context, 'Highlight', Attribute.background, const [
                    Color(0xFFFFF3B0), Color(0xFFFFD6D6), Color(0xFFCFE8CF),
                    Color(0xFFCFE0F2), Color(0xFFF3D9B1), Color(0xFFE2D4F0),
                  ], c, () => setState(() {}), 'highlight'),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _swatchRow(
  BuildContext context,
  String title,
  Attribute attribute,
  List<Color> colors,
  QuillController c,
  VoidCallback rebuild,
  String keyPrefix,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.labelMedium),
      const SizedBox(height: 6),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final color in colors)
            InkWell(
              key: ValueKey('$keyPrefix-${quillColorHex(color)!.substring(1)}'),
              onTap: () {
                applyQuillColor(c, attribute, color, toggle: true);
                rebuild();
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
              ),
            ),
        ],
      ),
    ],
  );
}

Widget _toggleIcon(
  QuillController c,
  Attribute attribute,
  IconData icon,
  String tooltip,
  VoidCallback rebuild,
) {
  return IconButton(
    key: ValueKey('style-${attribute.key}'),
    tooltip: tooltip,
    isSelected: _isToggled(c, attribute),
    icon: Icon(icon),
    onPressed: () {
      _toggle(c, attribute);
      rebuild();
    },
  );
}

/// Lists: bullet, numbered, checklist (toggle on the current line).
Future<void> showListsSheet(BuildContext context, QuillController c) {
  Future<void> apply(Attribute attribute) async {
    final index = c.selection.baseOffset;
    final length = (c.selection.extentOffset - index).abs();
    c.formatText(
      index,
      length,
      _isToggled(c, attribute) ? Attribute.clone(attribute, null) : attribute,
    );
  }

  return showCompactPicker<void>(
    context,
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PickerTitle('Lists'),
        for (final (attribute, icon, label) in const [
          (Attribute.ul, Icons.format_list_bulleted, 'Bullet list'),
          (Attribute.ol, Icons.format_list_numbered, 'Numbered list'),
          (Attribute.unchecked, Icons.check_box_outlined, 'Checklist'),
        ])
          ListTile(
            key: ValueKey('list-${attribute.value}'),
            leading: Icon(icon),
            title: Text(label),
            onTap: () {
              apply(attribute);
              Navigator.pop(context);
            },
          ),
      ],
    ),
  );
}

/// Indent / Alignment: alignment options plus indent in / out.
Future<void> showAlignSheet(BuildContext context, QuillController c) {
  return showCompactPicker<void>(
    context,
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PickerTitle('Indent / align'),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (attribute, icon, label) in const [
                  (Attribute.leftAlignment, Icons.format_align_left, 'Left'),
                  (Attribute.centerAlignment, Icons.format_align_center, 'Center'),
                  (Attribute.rightAlignment, Icons.format_align_right, 'Right'),
                  (Attribute.justifyAlignment, Icons.format_align_justify, 'Justify'),
                ])
                  ListTile(
                    key: ValueKey('align-${attribute.value}'),
                    leading: Icon(icon),
                    title: Text(label),
                    onTap: () {
                      c.formatText(c.selection.baseOffset, 0, attribute);
                      Navigator.pop(context);
                    },
                  ),
                ListTile(
                  key: const ValueKey('indent-in'),
                  leading: const Icon(Icons.format_indent_increase),
                  title: const Text('Indent'),
                  onTap: () {
                    c.indentSelection(true);
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  key: const ValueKey('indent-out'),
                  leading: const Icon(Icons.format_indent_decrease),
                  title: const Text('Outdent'),
                  onTap: () {
                    c.indentSelection(false);
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Insert Timestamp: `— HH:mm ` at the cursor.
void insertTimestamp(QuillController c, String line) {
  final cursor = c.selection.baseOffset.clamp(0, c.document.length - 1);
  c.replaceText(
    cursor,
    0,
    line,
    TextSelection.collapsed(offset: cursor + line.length),
  );
}
