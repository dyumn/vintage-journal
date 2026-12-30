// ignore_for_file: annotate_overrides
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/material.dart' show Brightness;
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/repositories/journal_stores.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';
import 'package:vintage_journal/core/theme/theme_settings.dart';

/// Key / JSON-value settings store, plus typed accessors for the Theme Design
/// settings (Light/Dark + font preset).
class SettingsRepository implements SettingsStore {
  SettingsRepository(this._db);

  final AppDatabase _db;

  static const String themeSettingsKey = 'theme.settings';

  Future<String?> read(String key) async {
    final row = await (_db.select(_db.appSettings)
          ..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.valueJson;
  }

  Future<void> write(String key, String valueJson) {
    return _db.into(_db.appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(key: key, valueJson: Value(valueJson)),
    );
  }

  Future<void> remove(String key) {
    return (_db.delete(_db.appSettings)..where((t) => t.key.equals(key))).go();
  }

  Stream<String?> watch(String key) {
    return (_db.select(_db.appSettings)..where((t) => t.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.valueJson);
  }

  // -- Theme Design ----------------------------------------------------------

  Future<ThemeSettings?> readThemeSettings() async =>
      decodeThemeSettings(await read(themeSettingsKey));

  Future<void> writeThemeSettings(ThemeSettings settings) {
    return write(themeSettingsKey, encodeThemeSettings(settings));
  }

  Stream<ThemeSettings?> watchThemeSettings() =>
      watch(themeSettingsKey).map(decodeThemeSettings);

  static String encodeThemeSettings(ThemeSettings s) => jsonEncode({
    'brightness': s.brightness.name,
    'fontPreset': s.fontPreset.name,
  });

  static ThemeSettings? decodeThemeSettings(String? json) {
    if (json == null) return null;
    final map = jsonDecode(json) as Map<String, dynamic>;
    return ThemeSettings(
      brightness: Brightness.values.byName(map['brightness'] as String),
      fontPreset: FontPreset.values.byName(map['fontPreset'] as String),
    );
  }
}
