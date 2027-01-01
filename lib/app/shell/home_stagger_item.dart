import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/motion_spec.dart';
import '../../core/theme/theme_context.dart';

/// Staggered entrance (`list.stagger`): fade plus 16 px rise in reading order.
///
/// Under reduced motion (`fade` policy), travel is skipped and only a short
/// cross-fade plays using [MotionSpec.reducedFadeDuration].
class HomeStaggerItem extends StatefulWidget {
  const HomeStaggerItem({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<HomeStaggerItem> createState() => _HomeStaggerItemState();
}

class _HomeStaggerItemState extends State<HomeStaggerItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _delayTimer;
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
    final bool reduced = MotionSpec.isReduced(context);
    _controller.duration = motion.gate(
      context,
      motion.listStaggerDuration,
      'fade',
    );
    if (reduced) {
      _controller.forward();
      return;
    }
    final int clampedIndex = widget.index.clamp(0, motion.staggerMax - 1);
    final Duration delay = motion.staggerStep * clampedIndex;
    if (delay == Duration.zero) {
      _controller.forward();
    } else {
      _delayTimer = Timer(delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MotionSpec motion = context.motion;
    final bool reduced = MotionSpec.isReduced(context);
    final Animation<double> curved = CurvedAnimation(
      parent: _controller,
      curve: motion.enterCurve,
    );
    return AnimatedBuilder(
      animation: curved,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double t = curved.value;
        final double dy = reduced ? 0 : (1 - t) * motion.enterTravel;
        return Opacity(
          opacity: t.clamp(0, 1),
          child: Transform.translate(offset: Offset(0, dy), child: child),
        );
      },
    );
  }
}
