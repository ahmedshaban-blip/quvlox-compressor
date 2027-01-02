import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Paints the concentric compression squircle matching `assets/icon/splash_mark.png`.
///
/// Uses [PathMetric] to trace the outer frame first (0.0 -> 0.62), then draws
/// the inner compressed core outline (0.35 -> 0.85) and fills it (0.68 -> 1.0).
class SplashMarkPainter extends CustomPainter {
  const SplashMarkPainter({
    required this.progress,
    required this.primaryColor,
    required this.accentColor,
  });

  final double progress;
  final Color primaryColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double clamped = progress.clamp(0.0, 1.0);
    final double side = size.shortestSide;
    final Offset center = size.center(Offset.zero);

    final double outerSide = side * 0.82;
    final double outerStroke = side * 0.088;
    final RRect outerRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: outerSide, height: outerSide),
      Radius.circular(outerSide * 0.27),
    );
    final Path outerPath = Path()..addRRect(outerRect);

    final double outerT = _interval(clamped, 0.0, 0.62);
    _drawPartialStroke(
      canvas,
      outerPath,
      outerT,
      Paint()
        ..color = primaryColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = outerStroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final double innerSide = side * 0.39;
    final RRect innerRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: innerSide, height: innerSide),
      Radius.circular(innerSide * 0.28),
    );
    final Path innerPath = Path()..addRRect(innerRect);

    final double innerStrokeT = _interval(clamped, 0.32, 0.84);
    if (innerStrokeT > 0) {
      _drawPartialStroke(
        canvas,
        innerPath,
        innerStrokeT,
        Paint()
          ..color = accentColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = outerStroke * 0.55
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    final double innerFillT = _interval(clamped, 0.62, 1.0);
    if (innerFillT > 0) {
      canvas.drawRRect(
        innerRect,
        Paint()
          ..color = primaryColor.withValues(alpha: innerFillT)
          ..style = PaintingStyle.fill,
      );
    }
  }

  void _drawPartialStroke(Canvas canvas, Path path, double t, Paint paint) {
    if (t <= 0) return;
    if (t >= 1) {
      canvas.drawPath(path, paint);
      return;
    }
    for (final PathMetric metric in path.computeMetrics()) {
      final Path extract = metric.extractPath(0, metric.length * t);
      canvas.drawPath(extract, paint);
    }
  }

  double _interval(double value, double begin, double end) {
    if (value <= begin) return 0;
    if (value >= end) return 1;
    return (value - begin) / (end - begin);
  }

  @override
  bool shouldRepaint(covariant SplashMarkPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor;
  }
}
