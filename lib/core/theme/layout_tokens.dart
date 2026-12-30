// Layout constants from the master plan.

/// Readability rule (section 1.2): on desktop the entry editor and reader
/// sit in a centered column of [min]-[max] logical pixels (~65-70 characters).
abstract final class ReadingWidth {
  static const double min = 680;
  static const double max = 720;
}

/// Adaptive shell breakpoint (section 3.1): below this width the app uses the
/// Android bottom-bar layout; at or above it the desktop rail layout.
abstract final class AppBreakpoint {
  static const double expandedMin = 720;

  /// Phase 3.5: three-pane vintage desktop home with left spine and companion.
  static const double desktopMin = 1100;
}

/// Book-inspired corner radii used consistently in Light and Dark modes.
abstract final class VintageRadii {
  /// Outer folio sheets (home, editor) and dialogs.
  static const double folio = 16;

  /// Inner cards, photo frames and form fields.
  static const double card = 12;

  /// Fully rounded pills: buttons, chips, mood tags, backfill tags.
  static const double pill = 999;
}

/// Fixed widths of the Phase 3.5 desktop panes.
abstract final class DesktopPane {
  static const double spine = 220;
  static const double companion = 280;
  static const double folioMax = 760;
  static const double editorFolioMax = 780;
  static const double pickerMax = 420;
}
