import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';
import '../../features/image_resize/domain/entities/resize_source.dart';
import '../../features/media_pick/domain/entities/media_pick_failure.dart';
import '../../features/media_pick/domain/entities/picked_media.dart';
import '../../features/media_pick/domain/services/media_picker.dart';
import '../../features/media_pick/presentation/logic/pick_failure_message.dart';
import '../../l10n/generated/app_localizations.dart';
import '../routes.dart';

/// Secondary home entry for resizing one image.
class HomeResizeTile extends StatelessWidget {
  const HomeResizeTile({super.key});

  Future<void> _pick(BuildContext context) async {
    final NavigatorState navigator = Navigator.of(context);
    try {
      final PickedMedia? media = await RepositoryProvider.of<MediaPicker>(
        context,
      ).pickImage();
      if (media == null || !context.mounted) return;
      await navigator.pushNamed(
        AppRoutes.resize,
        arguments: ResizeSource(bytes: media.bytes, fileName: media.fileName),
      );
    } on MediaPickFailure catch (failure) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            pickFailureMessage(AppLocalizations.of(context), failure.code),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Semantics(
      button: true,
      child: Material(
        color: colors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.large),
          side: BorderSide(color: colors.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _pick(context),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: AppSpacing.xxl,
                  height: AppSpacing.xxl,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.medium),
                      border: Border.all(color: colors.borderSubtle),
                    ),
                    child: Icon(
                      Icons.aspect_ratio_outlined,
                      size: 20,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        l10n.resizeHomeCta,
                        style: AppTypography.body.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        l10n.resizeHomeHint,
                        style: AppTypography.label.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: colors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
