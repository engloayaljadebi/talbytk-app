/// Shared responsive breakpoints in logical pixels.
///
/// Feature screens should use these values instead of defining local width
/// thresholds. This file only centralizes the scale; it does not change any
/// screen layout by itself.
class AppBreakpoints {
  AppBreakpoints._();

  static const double compact = 600;
  static const double medium = 840;
  static const double expanded = 1200;

  static bool isCompact(double width) => width < compact;
  static bool isMedium(double width) => width >= compact && width < medium;
  static bool isExpanded(double width) => width >= medium && width < expanded;
  static bool isWide(double width) => width >= expanded;
}
