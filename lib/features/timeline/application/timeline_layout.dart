import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/database_providers.dart';

/// Classic: date inside each card. Axis: left dotted timeline with mood
/// nodes.
enum TimelineLayout { classic, axis }

/// Timeline Style layout, persisted in `app_settings` (`timeline.layout`).
/// Best-effort like the theme settings: defaults where no store exists.
class TimelineLayoutNotifier extends Notifier<TimelineLayout> {
  static const String settingsKey = 'timeline.layout';

  bool _userTouched = false;

  @override
  TimelineLayout build() {
    _userTouched = false;
    unawaited(_hydrate());
    return TimelineLayout.classic;
  }

  void set(TimelineLayout layout) {
    _userTouched = true;
    state = layout;
    unawaited(_persist(layout));
  }

  Future<void> _hydrate() async {
    try {
      final repo = await ref.read(settingsRepositoryProvider.future);
      final raw = await repo.read(settingsKey);
      final name = raw == null
          ? null
          : (jsonDecode(raw) as Map<String, dynamic>)['layout'];
      if (!ref.mounted || _userTouched || name is! String) return;
      for (final value in TimelineLayout.values) {
        if (value.name == name) state = value;
      }
    } catch (_) {
      // No settings store here (web build, tests) — keep the default.
    }
  }

  Future<void> _persist(TimelineLayout layout) async {
    try {
      final repo = await ref.read(settingsRepositoryProvider.future);
      await repo.write(settingsKey, jsonEncode({'layout': layout.name}));
    } catch (_) {
      // No settings store here — stay in memory for this session.
    }
  }
}

final timelineLayoutProvider =
    NotifierProvider<TimelineLayoutNotifier, TimelineLayout>(
      TimelineLayoutNotifier.new,
    );
