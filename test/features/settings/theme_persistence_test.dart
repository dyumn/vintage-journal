import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/core/db/repositories/settings_repository.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';
import 'package:vintage_journal/core/theme/theme_settings.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/timeline_header.dart';

import '../../helpers/pump_journal.dart';

void main() {
  testWidgets('theme choice is loaded from the settings store on startup',
      (tester) async {
    final db = await createJournalDb();
    await SettingsRepository(db).writeThemeSettings(const ThemeSettings(
      brightness: Brightness.dark,
      fontPreset: FontPreset.warmBookshop,
    ));

    await pumpJournalApp(tester, database: db);

    final context = tester.element(find.byType(TimelineHeader));
    expect(Theme.of(context).scaffoldBackgroundColor, const Color(0xFF171719));
    expect(Theme.of(context).textTheme.bodyLarge?.fontFamily, 'Sorts Mill Goudy');
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
