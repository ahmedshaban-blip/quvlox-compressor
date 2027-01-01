import 'package:material_ui/material_ui.dart';

import '../../core/theme/motion_spec.dart';
import '../../core/theme/theme_context.dart';

/// Route push transition (`nav.push`): fade plus 16 px rise with `outCubic`.
///
/// Honours `MediaQuery.disableAnimations` (`instant` policy) by returning the
/// destination widget immediately with no travel.
Route<void> buildHomePushRoute({
  required WidgetBuilder builder,
  required RouteSettings settings,
}) {
  const MotionSpec spec = MotionSpec.medium;
  return PageRouteBuilder<void>(
    settings: settings,
    transitionDuration: spec.navPushDuration,
    reverseTransitionDuration: spec.navPushDuration,
    pageBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
    ) => builder(context),
    transitionsBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          if (MotionSpec.isReduced(context)) return child;
          final MotionSpec motion = context.motion;
          final Animation<double> curved = CurvedAnimation(
            parent: animation,
            curve: motion.enterCurve,
          );
          return AnimatedBuilder(
            animation: curved,
            child: child,
            builder: (BuildContext context, Widget? content) {
              final double t = curved.value;
              return Opacity(
                opacity: t.clamp(0, 1),
                child: Transform.translate(
                  offset: Offset(0, (1 - t) * motion.enterTravel),
                  child: content,
                ),
              );
            },
          );
        },
  );
}
