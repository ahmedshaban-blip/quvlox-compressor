import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';

/// Animated app title and concise promise line for the splash screen.
///
/// Renders whole lines rather than splitting glyphs so Arabic shaping stays intact.
class SplashWordmark extends StatelessWidget {
  const SplashWordmark({
    super.key,
    required this.title,
    required this.tagline,
    required this.titleProgress,
    required this.taglineProgress,
    required this.travel,
  });

  final String title;
  final String tagline;
  final double titleProgress;
  final double taglineProgress;
  final double travel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Opacity(
          opacity: titleProgress,
          child: Transform.translate(
            offset: Offset(0, (1 - titleProgress) * travel),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.display.copyWith(color: colors.textPrimary),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Opacity(
          opacity: taglineProgress,
          child: Transform.translate(
            offset: Offset(0, (1 - taglineProgress) * travel),
            child: Text(
              tagline,
              textAlign: TextAlign.center,
              style: AppTypography.label.copyWith(color: colors.textSecondary),
            ),
          ),
        ),
      ],
    );
  }
}
