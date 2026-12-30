import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' show Attribute, Document, QuillController;
import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/core/theme/app_theme.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';
import 'package:vintage_journal/features/editor/application/editor_colors.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/toolbar_sheets.dart';

Object? _attributeValue(List<dynamic> ops, String key) {
  for (final op in ops.whereType<Map>()) {
    final attributes = op['attributes'];
    if (attributes is Map && attributes.containsKey(key)) {
      return attributes[key];
    }
  }
  return null;
}

void main() {
  test('quillColorHex always emits #RRGGBB and null resets', () {
    expect(quillColorHex(const Color(0xFF8B3A3A)), '#8B3A3A');
    expect(quillColorHex(const Color(0xFF000000)), '#000000');
    expect(quillColorHex(const Color(0xFF0A0B0C)), '#0A0B0C');
    expect(quillColorHex(const Color(0x804E6E5D)), '#4E6E5D');
    expect(quillColorHex(null), isNull);

    final hex = quillColorHex(const Color(0xFFF3D9B1));
    expect(hex, matches(RegExp(r'^#[0-9A-F]{6}$')));
  });

  test('colors and background apply cleanly to QuillController', () {
    final controller = QuillController(
      document: Document.fromJson([
        {'insert': 'Hello\n'},
      ]),
      selection: const TextSelection(baseOffset: 0, extentOffset: 5),
    );
    addTearDown(controller.dispose);

    expect(
      () => applyQuillColor(controller, Attribute.color, const Color(0xFF8B3A3A)),
      returnsNormally,
    );
    expect(
      _attributeValue(controller.document.toDelta().toJson(), 'color'),
      '#8B3A3A',
    );

    expect(
      () => applyQuillColor(
        controller,
        Attribute.background,
        const Color(0xFFFFF3B0),
      ),
      returnsNormally,
    );
    expect(
      _attributeValue(controller.document.toDelta().toJson(), 'background'),
      '#FFF3B0',
    );

    expect(
      () => applyQuillColor(controller, Attribute.color, null),
      returnsNormally,
    );
    expect(
      _attributeValue(controller.document.toDelta().toJson(), 'color'),
      isNull,
    );
  });

  testWidgets('text style sheet swatches apply valid hex without throwing', (
    tester,
  ) async {
    final controller = QuillController(
      document: Document.fromJson([
        {'insert': 'Hello\n'},
      ]),
      selection: const TextSelection(baseOffset: 0, extentOffset: 5),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(
          brightness: Brightness.light,
          fontPreset: FontPreset.defaultPreset,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showTextStyleSheet(context, controller),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('color-8B3A3A')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      controller.getSelectionStyle().attributes[Attribute.color.key]?.value,
      '#8B3A3A',
    );

    await tester.tap(find.byKey(const ValueKey('highlight-FFF3B0')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      controller
          .getSelectionStyle()
          .attributes[Attribute.background.key]
          ?.value,
      '#FFF3B0',
    );
  });
}
