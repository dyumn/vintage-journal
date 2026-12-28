import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/database_providers.dart';
import 'package:vintage_journal/core/db/repositories/settings_repository.dart';
import 'package:vintage_journal/core/theme/app_theme.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';

/// User-selectable appearance: Light/Dark plus one of the four font presets.
class ThemeSettings {
  const ThemeSettings({
    this.brightness = Brightness.light,
    this.fontPreset = FontPreset.defaultPreset,
  });

  final Brightness brightness;
  final FontPreset fontPreset;

  ThemeSettings copyWith({Brightness? brightness, FontPreset? fontPreset}) {
    return ThemeSettings(
      brightness: brightness ?? this.brightness,
      fontPreset: fontPreset ?? this.fontPreset,
    );
  }
}

/// Light/Dark + font preset, hydrated from and persisted to the `app_settings`
/// table. Persistence is best-effort: where the store is unavailable (web
/// build, tests without a database) the in-memory defaults are used.
class ThemeSettingsNotifier extends Notifier<ThemeSettings> {
  bool _userTouched = false;

  @override
  ThemeSettings build() {
    _userTouched = false;
    unawaited(_hydrate());
    return const ThemeSettings();
  }

  void setBrightness(Brightness value) {
    _userTouched = true;
    state = state.copyWith(brightness: value);
    unawaited(_persist(state));
  }

  void setFontPreset(FontPreset value) {
    _userTouched = true;
    state = state.copyWith(fontPreset: value);
    unawaited(_persist(state));
  }

  Future<void> _hydrate() async {
    final repo = await _repository();
    if (repo == null || !ref.mounted) return;
    final saved = await repo.readThemeSettings();
    if (saved != null && !_userTouched && ref.mounted) state = saved;
  }

  Future<void> _persist(ThemeSettings settings) async {
    final repo = await _repository();
    if (repo != null) await repo.writeThemeSettings(settings);
  }

  /// The settings store, or null when it is unavailable on this platform.
  Future<SettingsRepository?> _repository() async {
    try {
      return await ref.read(settingsRepositoryProvider.future);
    } catch (_) {
      // No database here (web build, tests) — keep the in-memory defaults.
      return null;
    }
  }
}

final themeSettingsProvider =
    NotifierProvider<ThemeSettingsNotifier, ThemeSettings>(
      ThemeSettingsNotifier.new,
    );

/// The [ThemeData] for the current selection, rebuilt when either changes.
final appThemeDataProvider = Provider<ThemeData>((ref) {
  final settings = ref.watch(themeSettingsProvider);
  return buildAppTheme(
    brightness: settings.brightness,
    fontPreset: settings.fontPreset,
  );
});
