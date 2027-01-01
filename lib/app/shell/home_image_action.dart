import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';
import '../../features/media_pick/presentation/logic/pick_failure_message.dart';
import '../../features/media_pick/presentation/logic/pick_image_cubit.dart';
import '../../features/media_pick/presentation/logic/pick_image_state.dart';
import '../../l10n/generated/app_localizations.dart';
import 'home_action_card.dart';
import 'home_error_shake.dart';

/// Wired image-compression action card with inline error state.
class HomeImageAction extends StatelessWidget {
  const HomeImageAction({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return BlocBuilder<PickImageCubit, PickImageState>(
      builder: (BuildContext context, PickImageState state) {
        final bool picking = state is PickImagePicking;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            HomeActionCard(
              icon: Icons.add_photo_alternate_outlined,
              iconBackground: colors.primary.withValues(alpha: 0.12),
              iconColor: colors.primary,
              title: picking ? l10n.pickingFile : l10n.pickImageCta,
              subtitle: l10n.pickImageHint,
              formatsLabel: l10n.pickImageFormats,
              isLoading: picking,
              onPressed: () => context.read<PickImageCubit>().pick(),
            ),
            if (state is PickImageFailed) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              HomeErrorShake(
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colors.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadii.small),
                    border: Border.all(
                      color: colors.error.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.error_outline, size: 16, color: colors.error),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          pickFailureMessage(l10n, state.code),
                          style: AppTypography.label.copyWith(
                            color: colors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
