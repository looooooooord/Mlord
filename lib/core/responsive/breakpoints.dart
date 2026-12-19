import 'package:material_ui/material_ui.dart';

enum AppBreakpoint { compact, medium, expanded }

abstract final class AppBreakpoints {
  static const double compact = 600;
  static const double medium = 840;

  static AppBreakpoint of(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    if (width < compact) return AppBreakpoint.compact;
    if (width < medium) return AppBreakpoint.medium;
    return AppBreakpoint.expanded;
  }

  static bool isCompact(BuildContext context) =>
      of(context) == AppBreakpoint.compact;

  static bool isExpanded(BuildContext context) =>
      of(context) == AppBreakpoint.expanded;
}

/// Pure function for tests.
AppBreakpoint breakpointForWidth(double width) {
  if (width < AppBreakpoints.compact) return AppBreakpoint.compact;
  if (width < AppBreakpoints.medium) return AppBreakpoint.medium;
  return AppBreakpoint.expanded;
}