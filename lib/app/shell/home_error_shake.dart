import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/motion_spec.dart';
import '../../core/theme/theme_context.dart';

/// Inline error shake (`state.error`): 3 quick 4 px horizontal oscillations.
///
/// Under reduced motion (`instant` policy), no shake plays.
class HomeErrorShake extends StatefulWidget {
  const HomeErrorShake({super.key, required this.child});

  final Widget child;

  @override
  State<HomeErrorShake> createState() => _HomeErrorShakeState();
}

class _HomeErrorShakeState extends State<HomeErrorShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final MotionSpec motion = context.motion;
    final Duration duration = motion.gate(
      context,
      motion.errorDuration,
      'instant',
    );
    _controller.duration = duration;
    if (duration > Duration.zero) {
      _controller.forward();
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MotionSpec motion = context.motion;
    final Animation<double> curved = CurvedAnimation(
      parent: _controller,
      curve: motion.errorCurve,
    );
    return AnimatedBuilder(
      animation: curved,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double t = curved.value;
        final double dx =
            math.sin(t * math.pi * 6) * motion.errorShakeTravel * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
    );
  }
}
