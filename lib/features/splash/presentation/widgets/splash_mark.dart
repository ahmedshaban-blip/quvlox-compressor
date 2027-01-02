import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme_context.dart';
import 'splash_mark_painter.dart';

/// Displays the animated Quvlox concentric compression mark inside a repaint boundary.
class SplashMark extends StatelessWidget {
  const SplashMark({super.key, required this.progress, required this.size});

  final double progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: SplashMarkPainter(
            progress: progress,
            primaryColor: colors.primary,
            accentColor: colors.primary,
          ),
        ),
      ),
    );
  }
}
