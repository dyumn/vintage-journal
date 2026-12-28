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
}
