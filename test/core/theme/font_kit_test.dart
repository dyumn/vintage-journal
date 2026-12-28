import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/core/theme/app_fonts.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';

/// Guards the offline font kit: every family the code can ask for must be
/// declared in pubspec.yaml, and every declared font file must exist.
void main() {
  final lines = const LineSplitter()
      .convert(File('pubspec.yaml').readAsStringSync())
      .map((line) => line.trim())
      .toList();

  test('every AppFonts family is declared under flutter: fonts', () {
    for (final family in AppFonts.all) {
      expect(lines, contains('- family: $family'));
    }
  });

  test('every preset role resolves to a bundled family', () {
    for (final preset in FontPreset.values) {
      for (final family in [
        preset.displayFamily,
        preset.bodyFamily,
        preset.labelFamily,
      ]) {
        expect(AppFonts.all, contains(family), reason: preset.label);
      }
    }
  });

  test('every declared font asset ships with a licence and a file', () {
    final assets = [
      for (final line in lines)
        if (line.startsWith('- asset: ')) line.substring('- asset: '.length),
    ];
    expect(assets.length, 12);
    for (final asset in assets) {
      expect(File(asset).existsSync(), isTrue, reason: 'missing $asset');
      expect(
        File('${File(asset).parent.path}/OFL.txt').existsSync(),
        isTrue,
        reason: 'missing OFL.txt next to $asset',
      );
    }
  });
}
