import 'package:flutter/material.dart';

/// Weather codes stored in `entries.weather_code` (icon key + label).
class Weather {
  const Weather(this.code, this.label, this.icon);

  final String code;
  final String label;
  final IconData icon;

  static const List<Weather> all = [
    Weather('sunny', 'Sunny', Icons.wb_sunny_outlined),
    Weather('partly', 'Partly cloudy', Icons.wb_cloudy),
    Weather('cloudy', 'Cloudy', Icons.cloud_outlined),
    Weather('rain', 'Rain', Icons.grain),
    Weather('snow', 'Snow', Icons.ac_unit),
    Weather('wind', 'Windy', Icons.air),
    Weather('fog', 'Fog', Icons.blur_on),
    Weather('storm', 'Storm', Icons.thunderstorm_outlined),
  ];

  static Weather? byCode(String? code) {
    for (final w in all) {
      if (w.code == code) return w;
    }
    return null;
  }
}

/// Paper tints stored in `entries.paper_theme`.
class PaperTint {
  const PaperTint(this.key, this.label, this.color);

  final String key;
  final String label;
  final Color color;

  static const List<PaperTint> all = [
    PaperTint('parchment', 'Parchment', Color(0xFFF5ECD7)),
    PaperTint('rose', 'Rose', Color(0xFFF3DCD6)),
    PaperTint('sage', 'Sage', Color(0xFFDDE8D9)),
    PaperTint('sky', 'Sky', Color(0xFFD9E4EE)),
    PaperTint('sand', 'Sand', Color(0xFFEEE4CF)),
    PaperTint('lilac', 'Lilac', Color(0xFFE6DDEC)),
  ];

  static PaperTint byKey(String? key) {
    for (final t in all) {
      if (t.key == key) return t;
    }
    return all.first;
  }

  /// Paper colour that stays readable in Light and Dark: the tint blended
  /// 18 % over the theme surface. The default paper stays the crisp surface
  /// (`#1E1E20` Obsidian) in Dark mode instead of washing it grey.
  Color paperColor(
    Color surface, {
    Brightness brightness = Brightness.light,
  }) {
    if (brightness == Brightness.dark && key == all.first.key) return surface;
    return Color.alphaBlend(color.withValues(alpha: 0.18), surface);
  }
}
