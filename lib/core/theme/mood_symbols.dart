import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Distinct poetic symbols for the eight seeded moods (Phase 3.7).
IconData moodSymbolForLabel(String label) {
  final key = label.trim().toLowerCase();
  return switch (key) {
    'joy' => LucideIcons.sun,
    'satisfied' => LucideIcons.sparkles,
    'not bad' || 'not_bad' => LucideIcons.leaf,
    'so-so' || 'so_so' => LucideIcons.cloud,
    'depressed' => LucideIcons.moon,
    'sad' => LucideIcons.cloudRain,
    'unhappy' => LucideIcons.cloudFog,
    'angry' => LucideIcons.flame,
    _ => LucideIcons.cloud,
  };
}

/// Soft individual pastel fallback per mood when the stored colour is absent.
Color moodPastelTint(String label) {
  final key = label.trim().toLowerCase();
  return switch (key) {
    'joy' => const Color(0xFFB8E3C5),
    'satisfied' => const Color(0xFFF7D9B8),
    'not bad' || 'not_bad' => const Color(0xFFF6ECB8),
    'so-so' || 'so_so' => const Color(0xFFEDE9D9),
    'depressed' => const Color(0xFFC9D4F0),
    'sad' => const Color(0xFFDCCFF2),
    'unhappy' => const Color(0xFFD9CFCF),
    'angry' => const Color(0xFFF2C6C6),
    _ => const Color(0xFFE4DCC8),
  };
}
