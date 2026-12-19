import 'package:material_ui/material_ui.dart';

/// Unified motion system for Mlord. Durations and curves are read from here
/// instead of being written inline, so every animation shares one rhythm.
abstract final class AppMotionDuration {
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
  static const Duration page = Duration(milliseconds: 280);
  static const Duration theme = Duration(milliseconds: 320);
  static const Duration press = Duration(milliseconds: 120);
  static const Duration staggerStep = Duration(milliseconds: 40);
  static const Duration maxStagger = Duration(milliseconds: 320);
}

abstract final class AppMotionCurve {
  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeInOutCubic;
  static const Curve enter = Curves.easeOut;
  static const Curve exit = Curves.easeIn;
  static const Curve decelerate = Curves.decelerate;
  static const Curve accelerate = Curves.easeInCubic;
  static const Curve sharedAxis = Curves.easeInOutCubic;
}

/// Returns true when the platform asked to reduce motion.
bool reduceMotionOf(BuildContext context) {
  return MediaQuery.maybeOf(context)?.disableAnimations ?? false;
}

/// Duration that collapses to zero when motion is reduced.
Duration motionDuration(BuildContext context, Duration base) {
  return reduceMotionOf(context) ? Duration.zero : base;
}

/// Curve that becomes linear when motion is reduced.
Curve motionCurve(BuildContext context, Curve base) {
  return reduceMotionOf(context) ? Curves.linear : base;
}