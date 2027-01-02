import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// App-wide motion tokens following the Quvlox `medium` pace catalogue.
///
/// Widgets read durations and curves from `context.motion` and pass durations
/// through [gate] so `MediaQuery.disableAnimations` is always honoured.
@immutable
class MotionSpec extends ThemeExtension<MotionSpec> {
  const MotionSpec({
    required this.navPushDuration,
    required this.listStaggerDuration,
    required this.staggerStep,
    required this.staggerMax,
    required this.pressDuration,
    required this.errorDuration,
    required this.reducedFadeDuration,
    required this.enterTravel,
    required this.pressScale,
    required this.errorShakeTravel,
    required this.enterCurve,
    required this.errorCurve,
    required this.splashLogoDuration,
    required this.splashLogoCurve,
    required this.splashWordmarkStagger,
    required this.splashWordmarkDuration,
    required this.splashWordmarkTravel,
    required this.splashExitDuration,
    required this.splashExitCurve,
    required this.splashExitScale,
    required this.splashSkipUnlockDuration,
    required this.splashHoldDuration,
  });

  final Duration navPushDuration;
  final Duration listStaggerDuration;
  final Duration staggerStep;
  final int staggerMax;
  final Duration pressDuration;
  final Duration errorDuration;
  final Duration reducedFadeDuration;
  final double enterTravel;
  final double pressScale;
  final double errorShakeTravel;
  final Curve enterCurve;
  final Curve errorCurve;
  final Duration splashLogoDuration;
  final Curve splashLogoCurve;
  final Duration splashWordmarkStagger;
  final Duration splashWordmarkDuration;
  final double splashWordmarkTravel;
  final Duration splashExitDuration;
  final Curve splashExitCurve;
  final double splashExitScale;
  final Duration splashSkipUnlockDuration;
  final Duration splashHoldDuration;

  static const MotionSpec medium = MotionSpec(
    navPushDuration: Duration(milliseconds: 600),
    listStaggerDuration: Duration(milliseconds: 450),
    staggerStep: Duration(milliseconds: 35),
    staggerMax: 5,
    pressDuration: Duration(milliseconds: 120),
    errorDuration: Duration(milliseconds: 180),
    reducedFadeDuration: Duration(milliseconds: 100),
    enterTravel: 16,
    pressScale: 0.97,
    errorShakeTravel: 4,
    enterCurve: Curves.easeOutCubic,
    errorCurve: Curves.easeInOutCubic,
    // Splash motion values chosen from docs/motion/splash.html (bold).
    splashLogoDuration: Duration(milliseconds: 1600),
    splashLogoCurve: Curves.linear,
    splashWordmarkStagger: Duration(milliseconds: 40),
    splashWordmarkDuration: Duration(milliseconds: 400),
    splashWordmarkTravel: 14,
    splashExitDuration: Duration(milliseconds: 760),
    splashExitCurve: Curves.easeInOutCubic,
    splashExitScale: 0.98,
    splashSkipUnlockDuration: Duration(milliseconds: 400),
    splashHoldDuration: Duration(milliseconds: 700),
  );

  /// Returns true when the platform requests reduced motion.
  static bool isReduced(BuildContext context) {
    return MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  }

  /// Gates [duration] using the catalogue policy (`instant`, `fade`, `none`).
  Duration gate(BuildContext context, Duration duration, String policy) {
    if (!isReduced(context)) return duration;
    return switch (policy) {
      'instant' => Duration.zero,
      'fade' => reducedFadeDuration,
      _ => duration,
    };
  }

  @override
  MotionSpec copyWith({
    Duration? navPushDuration,
    Duration? listStaggerDuration,
    Duration? staggerStep,
    int? staggerMax,
    Duration? pressDuration,
    Duration? errorDuration,
    Duration? reducedFadeDuration,
    double? enterTravel,
    double? pressScale,
    double? errorShakeTravel,
    Curve? enterCurve,
    Curve? errorCurve,
    Duration? splashLogoDuration,
    Curve? splashLogoCurve,
    Duration? splashWordmarkStagger,
    Duration? splashWordmarkDuration,
    double? splashWordmarkTravel,
    Duration? splashExitDuration,
    Curve? splashExitCurve,
    double? splashExitScale,
    Duration? splashSkipUnlockDuration,
    Duration? splashHoldDuration,
  }) {
    return MotionSpec(
      navPushDuration: navPushDuration ?? this.navPushDuration,
      listStaggerDuration: listStaggerDuration ?? this.listStaggerDuration,
      staggerStep: staggerStep ?? this.staggerStep,
      staggerMax: staggerMax ?? this.staggerMax,
      pressDuration: pressDuration ?? this.pressDuration,
      errorDuration: errorDuration ?? this.errorDuration,
      reducedFadeDuration: reducedFadeDuration ?? this.reducedFadeDuration,
      enterTravel: enterTravel ?? this.enterTravel,
      pressScale: pressScale ?? this.pressScale,
      errorShakeTravel: errorShakeTravel ?? this.errorShakeTravel,
      enterCurve: enterCurve ?? this.enterCurve,
      errorCurve: errorCurve ?? this.errorCurve,
      splashLogoDuration: splashLogoDuration ?? this.splashLogoDuration,
      splashLogoCurve: splashLogoCurve ?? this.splashLogoCurve,
      splashWordmarkStagger:
          splashWordmarkStagger ?? this.splashWordmarkStagger,
      splashWordmarkDuration:
          splashWordmarkDuration ?? this.splashWordmarkDuration,
      splashWordmarkTravel: splashWordmarkTravel ?? this.splashWordmarkTravel,
      splashExitDuration: splashExitDuration ?? this.splashExitDuration,
      splashExitCurve: splashExitCurve ?? this.splashExitCurve,
      splashExitScale: splashExitScale ?? this.splashExitScale,
      splashSkipUnlockDuration:
          splashSkipUnlockDuration ?? this.splashSkipUnlockDuration,
      splashHoldDuration: splashHoldDuration ?? this.splashHoldDuration,
    );
  }

  @override
  MotionSpec lerp(ThemeExtension<MotionSpec>? other, double t) {
    if (other is! MotionSpec) return this;
    return MotionSpec(
      navPushDuration: t < 0.5 ? navPushDuration : other.navPushDuration,
      listStaggerDuration: t < 0.5
          ? listStaggerDuration
          : other.listStaggerDuration,
      staggerStep: t < 0.5 ? staggerStep : other.staggerStep,
      staggerMax: t < 0.5 ? staggerMax : other.staggerMax,
      pressDuration: t < 0.5 ? pressDuration : other.pressDuration,
      errorDuration: t < 0.5 ? errorDuration : other.errorDuration,
      reducedFadeDuration: t < 0.5
          ? reducedFadeDuration
          : other.reducedFadeDuration,
      enterTravel: lerpDouble(enterTravel, other.enterTravel, t)!,
      pressScale: lerpDouble(pressScale, other.pressScale, t)!,
      errorShakeTravel: lerpDouble(
        errorShakeTravel,
        other.errorShakeTravel,
        t,
      )!,
      enterCurve: t < 0.5 ? enterCurve : other.enterCurve,
      errorCurve: t < 0.5 ? errorCurve : other.errorCurve,
      splashLogoDuration: t < 0.5
          ? splashLogoDuration
          : other.splashLogoDuration,
      splashLogoCurve: t < 0.5 ? splashLogoCurve : other.splashLogoCurve,
      splashWordmarkStagger: t < 0.5
          ? splashWordmarkStagger
          : other.splashWordmarkStagger,
      splashWordmarkDuration: t < 0.5
          ? splashWordmarkDuration
          : other.splashWordmarkDuration,
      splashWordmarkTravel: lerpDouble(
        splashWordmarkTravel,
        other.splashWordmarkTravel,
        t,
      )!,
      splashExitDuration: t < 0.5
          ? splashExitDuration
          : other.splashExitDuration,
      splashExitCurve: t < 0.5 ? splashExitCurve : other.splashExitCurve,
      splashExitScale: lerpDouble(splashExitScale, other.splashExitScale, t)!,
      splashSkipUnlockDuration: t < 0.5
          ? splashSkipUnlockDuration
          : other.splashSkipUnlockDuration,
      splashHoldDuration: t < 0.5
          ? splashHoldDuration
          : other.splashHoldDuration,
    );
  }
}
