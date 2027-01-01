import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/size_line.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// The original and the result, one under the other, each playable.
///
/// A number is not proof that a video still looks right, so the two files sit
/// together and can be played back to back.
class VideoComparison extends StatelessWidget {
  const VideoComparison({
    super.key,
    required this.originalSize,
    required this.compressedSize,
    required this.originalSurface,
    required this.compressedSurface,
  });

  final int originalSize;
  final int compressedSize;
  final Widget originalSurface;
  final Widget compressedSurface;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizeLine(label: l10n.beforeLabel, bytes: originalSize),
        const SizedBox(height: AppSpacing.xs),
        originalSurface,
        const SizedBox(height: AppSpacing.lg),
        SizeLine(label: l10n.afterLabel, bytes: compressedSize),
        const SizedBox(height: AppSpacing.xs),
        compressedSurface,
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.videoComparisonHint,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.colors.textSecondary),
        ),
      ],
    );
  }
}
