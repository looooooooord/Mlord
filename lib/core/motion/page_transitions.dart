import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Fade-through: fade out then fade in with a slight scale.
class FadeThroughTransition extends StatelessWidget {
  const FadeThroughTransition({
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
    super.key,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Animation<double> fade = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOut,
    );
    return FadeTransition(
      opacity: fade,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.96, end: 1).animate(fade),
        child: child,
      ),
    );
  }
}

/// Shared axis horizontal: slide + fade along the horizontal axis.
class SharedAxisHorizontalTransition extends StatelessWidget {
  const SharedAxisHorizontalTransition({
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
    super.key,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Animation<double> curved = CurvedAnimation(
      parent: animation,
      curve: AppMotionCurve.sharedAxis,
    );
    final Animation<Offset> slide = Tween<Offset>(
      begin: const Offset(0.08, 0),
      end: Offset.zero,
    ).animate(curved);
    return SlideTransition(
      position: slide,
      child: FadeTransition(opacity: curved, child: child),
    );
  }
}

/// Reader/large dialog: fade with slight scale.
class FadeScaleTransition extends StatelessWidget {
  const FadeScaleTransition({
    required this.animation,
    required this.child,
    super.key,
  });

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Animation<double> curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.98, end: 1).animate(curved),
        child: child,
      ),
    );
  }
}