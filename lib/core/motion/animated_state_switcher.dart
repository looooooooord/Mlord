import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Cross-fades between loading/empty/error/content states.
class AnimatedStateSwitcher extends StatelessWidget {
  const AnimatedStateSwitcher({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: motionDuration(context, AppMotionDuration.fast),
      switchInCurve: motionCurve(context, Curves.easeOut),
      switchOutCurve: motionCurve(context, Curves.easeIn),
      child: child,
    );
  }
}