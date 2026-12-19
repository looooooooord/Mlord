import 'package:material_ui/material_ui.dart';

import 'breakpoints.dart';

/// Builds different layouts based on the current breakpoint.
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    required this.compact,
    this.medium,
    this.expanded,
    super.key,
  });

  final WidgetBuilder compact;
  final WidgetBuilder? medium;
  final WidgetBuilder? expanded;

  @override
  Widget build(BuildContext context) {
    final AppBreakpoint bp = AppBreakpoints.of(context);
    if (bp == AppBreakpoint.expanded && expanded != null) {
      return expanded!(context);
    }
    if (bp == AppBreakpoint.medium && medium != null) {
      return medium!(context);
    }
    return compact(context);
  }
}

/// Centers content with a max width on very large screens.
class ContentWidthConstraint extends StatelessWidget {
  const ContentWidthConstraint({
    required this.child,
    this.maxWidth = 1000,
    super.key,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}