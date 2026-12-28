import 'package:flutter/material.dart';

/// Book-cloth notebook cover swatches (`accentBookCloth`, master plan section
/// 1.1). Shared by Light and Dark mode. [imprint] is the default ink for the
/// monogram, title and year stamp on the cover.
enum BookCloth {
  slate(color: Color(0xFF4E7496)),
  olive(color: Color(0xFF647247)),
  espresso(color: Color(0xFF5C4332)),
  oxblood(color: Color(0xFF6B3636)),
  charcoal(color: Color(0xFF2C2B29)),
  rose(color: Color(0xFFD9B6B6), imprint: Color(0xFF1E252B)),
  cream(color: Color(0xFFECE7DB), imprint: Color(0xFF1E252B));

  const BookCloth({
    required this.color,
    this.imprint = const Color(0xFFECE7DB),
  });

  /// Cloth colour.
  final Color color;

  /// Legible ink for text stamped on [color].
  final Color imprint;

  /// Display name, e.g. `Slate`.
  String get label => '${name[0].toUpperCase()}${name.substring(1)}';
}
