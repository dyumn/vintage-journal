import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' show Attribute, QuillController;

/// Converts a Flutter [Color] to the `#RRGGBB` string that `flutter_quill`
/// requires for `color` and `background` attributes. `null` resets the
/// attribute to its default (no colour).
String? quillColorHex(Color? color) {
  if (color == null) return null;
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

/// Applies [attribute] (`Attribute.color` or `Attribute.background`) to the
/// current selection using a valid `#RRGGBB` value. A `null` [color] resets
/// the attribute; with [toggle] a tap on the already-selected colour resets it.
void applyQuillColor(
  QuillController controller,
  Attribute attribute,
  Color? color, {
  bool toggle = false,
}) {
  final hex = quillColorHex(color);
  final current =
      controller.getSelectionStyle().attributes[attribute.key]?.value;
  final value = hex == null || (toggle && current == hex) ? null : hex;
  final index = controller.selection.baseOffset;
  final length = (controller.selection.extentOffset - index).abs();
  controller.formatText(index, length, Attribute.clone(attribute, value));
}
