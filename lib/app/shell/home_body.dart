import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_layout.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';
import '../../features/media_pick/presentation/widgets/pick_image_button.dart';
import 'pick_batch_button.dart';
import 'pick_video_button.dart';
import '../../l10n/generated/app_localizations.dart';

/// What the home screen says before the first feature lands.
///
/// Pure layout: it takes nothing but the localisations it reads, and it calls
/// nothing. The compress actions arrive in P1, with the engines behind them.
///
/// The text sits in a column pinned to the start edge (the right in Arabic)
/// and capped at [AppLayout.contentMax], so a wide window does not stretch a
/// line across the whole screen. `Align` is what pins it: a bare `Column`
/// under loose constraints shrink-wraps to its widest line, which leaves the
/// block stranded at the left edge of a right-to-left screen.
class HomeBody extends StatelessWidget {
  const HomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.contentMax),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  l10n.homeHeadline,
                  style: AppTypography.display.copyWith(
                    color: context.colors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.homeBody,
                  style: AppTypography.body.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const PickImageButton(),
                const SizedBox(height: AppSpacing.sm),
                const PickVideoButton(),
                const SizedBox(height: AppSpacing.sm),
                const PickBatchButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
