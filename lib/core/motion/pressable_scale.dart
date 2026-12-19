import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Unified press feedback: scales down to 0.97 during press and springs back.
/// Honours reduce-motion by skipping the scale animation.
class PressableScale extends StatefulWidget {
  const PressableScale({
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.97,
    this.haptic = false,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool haptic;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotionDuration.press,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 1,
    end: widget.scale,
  ).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeOut),
  );

  bool _pressed = false;

  void _down() {
    if (_pressed) return;
    _pressed = true;
    if (widget.haptic) HapticFeedback.selectionClick();
    if (!reduceMotionOf(context)) _controller.forward();
  }

  void _up() {
    if (!_pressed) return;
    _pressed = false;
    if (!reduceMotionOf(context)) _controller.reverse();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget child = ScaleTransition(scale: _scale, child: widget.child);
    if (widget.onTap == null && widget.onLongPress == null) return child;
    return GestureDetector(
      onTapDown: (_) => _down(),
      onTapUp: (_) => _up(),
      onTapCancel: _up,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      behavior: HitTestBehavior.opaque,
      child: child,
    );
  }
}