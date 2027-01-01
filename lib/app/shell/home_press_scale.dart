import 'package:material_ui/material_ui.dart';

import '../../core/theme/motion_spec.dart';
import '../../core/theme/theme_context.dart';

/// Tactile press scale (`button.press`): scales down on pointer down.
///
/// Policy is `none` per catalogue: subtle pointer feedback aids clarity and is
/// not a vestibular trigger.
class HomePressScale extends StatefulWidget {
  const HomePressScale({super.key, required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  State<HomePressScale> createState() => _HomePressScaleState();
}

class _HomePressScaleState extends State<HomePressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final MotionSpec motion = context.motion;
    return Listener(
      onPointerDown: widget.enabled ? (_) => _setPressed(true) : null,
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed && widget.enabled ? motion.pressScale : 1,
        duration: motion.gate(context, motion.pressDuration, 'none'),
        curve: motion.enterCurve,
        child: widget.child,
      ),
    );
  }
}
