import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/motion_spec.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../widgets/splash_body.dart';

/// Animated launch screen that plays the chosen Quvlox motion once and enters Home.
///
/// Motion values come strictly from `context.motion` (`MotionSpec`):
/// - `logo.path-draw`: 1600 ms, `Curves.linear` (`reduced: fade`)
/// - `wordmark.glyph-stagger`: 40 ms step, 14 px rise, `Curves.easeOutCubic`
/// - `splash.exit`: 760 ms, `Curves.easeInOutCubic`, scale `1 -> 0.98`, opacity `1 -> 0`
/// Tapping anywhere after 400 ms skips straight to Home.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.onFinished});

  final VoidCallback? onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _enterController;
  late final AnimationController _exitController;
  bool _started = false;
  bool _exiting = false;
  bool _navigated = false;
  Timer? _holdTimer;
  final Stopwatch _elapsed = Stopwatch();

  @override
  void initState() {
    super.initState();
    _enterController = AnimationController(vsync: this);
    _exitController = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Wait until the first Flutter frame renders so cold-start handoff
    // from the OS native splash never eats the animation timeline.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _startSequence();
    });
  }

  Future<void> _startSequence() async {
    final MotionSpec motion = context.motion;
    final Duration logoDur = motion.gate(
      context,
      motion.splashLogoDuration,
      'fade',
    );
    final Duration exitDur = motion.gate(
      context,
      motion.splashExitDuration,
      'fade',
    );

    _enterController.duration = logoDur;
    _exitController.duration = exitDur;
    _elapsed.start();

    await _enterController.forward();
    if (!mounted || _exiting) return;
    // Hold the settled brand mark briefly so users can read it before exit.
    _holdTimer = Timer(motion.splashHoldDuration, () {
      if (!mounted || _exiting) return;
      _runExit();
    });
  }

  void _handleSkip() {
    if (_exiting || _navigated) return;
    if (_elapsed.elapsed < context.motion.splashSkipUnlockDuration) return;
    _holdTimer?.cancel();
    _runExit();
  }

  Future<void> _runExit() async {
    if (_exiting || _navigated) return;
    _holdTimer?.cancel();
    _exiting = true;
    await _exitController.forward();
    if (!mounted || _navigated) return;
    _navigated = true;
    if (widget.onFinished != null) {
      widget.onFinished!();
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _enterController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  double _staggered(double value, int index, MotionSpec motion) {
    final double totalMs = motion.splashLogoDuration.inMilliseconds.toDouble();
    final double start =
        (0.42 * totalMs + index * motion.splashWordmarkStagger.inMilliseconds) /
        totalMs;
    final double end =
        (start + motion.splashWordmarkDuration.inMilliseconds / totalMs).clamp(
          0.0,
          1.0,
        );
    if (value <= start) return 0;
    if (value >= end) return 1;
    return motion.enterCurve.transform((value - start) / (end - start));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MotionSpec motion = context.motion;
    final bool reduced = MotionSpec.isReduced(context);

    return Scaffold(
      backgroundColor: context.colors.background,
      body: Semantics(
        button: true,
        label: l10n.appTitle,
        hint: l10n.splashSkipHint,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _handleSkip,
          child: AnimatedBuilder(
            animation: Listenable.merge(<Listenable>[
              _enterController,
              _exitController,
            ]),
            builder: (BuildContext context, _) {
              final double enterT = motion.splashLogoCurve.transform(
                _enterController.value,
              );
              final double exitT = motion.splashExitCurve.transform(
                _exitController.value,
              );
              final double exitScale = reduced
                  ? 1.0
                  : 1.0 - ((1.0 - motion.splashExitScale) * exitT);
              final double frameOpacity =
                  (reduced ? enterT : 1.0) * (1.0 - exitT);
              return Opacity(
                opacity: frameOpacity,
                child: Transform.scale(
                  scale: exitScale,
                  child: SplashBody(
                    logoProgress: reduced ? 1.0 : enterT,
                    titleProgress: reduced
                        ? 1.0
                        : _staggered(enterT, 0, motion),
                    taglineProgress: reduced
                        ? 1.0
                        : _staggered(enterT, 1, motion),
                    pillProgress: reduced ? 1.0 : _staggered(enterT, 2, motion),
                    travel: reduced ? 0.0 : motion.splashWordmarkTravel,
                    title: l10n.appTitle,
                    tagline: l10n.splashTagline,
                    offlineBadge: l10n.homeOfflineBadge,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
