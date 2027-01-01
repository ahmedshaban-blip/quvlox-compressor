import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../result/presentation/logic/result_export_cubit.dart';
import '../../../result/presentation/logic/result_export_state.dart';

/// Animated, semantic status banner for saving/sharing results.
/// Collapses completely when idle so it consumes zero vertical space.
class ExportStatusLine extends StatelessWidget {
  const ExportStatusLine({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocBuilder<ResultExportCubit, ResultExportState>(
      builder: (BuildContext context, ResultExportState state) {
        final Widget content = switch (state) {
          ResultExportIdle() => const SizedBox.shrink(
            key: ValueKey<String>('idle'),
          ),
          ResultExportWorking() => _StatusBanner(
            key: const ValueKey<String>('working'),
            message: l10n.savingFile,
            color: context.colors.primary,
            leading: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: context.colors.primary,
              ),
            ),
          ),
          ResultExportSaved() => _StatusBanner(
            key: const ValueKey<String>('saved'),
            message: l10n.savedLabel,
            color: context.colors.success,
            leading: Icon(
              Icons.check_circle_rounded,
              size: 18,
              color: context.colors.success,
            ),
          ),
          ResultExportDenied() => _StatusBanner(
            key: const ValueKey<String>('denied'),
            message: l10n.saveDeniedUseShare,
            color: context.colors.warning,
            leading: Icon(
              Icons.lock_outline_rounded,
              size: 18,
              color: context.colors.warning,
            ),
          ),
          ResultExportFailed(:final bool saving) => _StatusBanner(
            key: ValueKey<String>(saving ? 'save-failed' : 'share-failed'),
            message: saving ? l10n.saveFailedLabel : l10n.shareFailedLabel,
            color: context.colors.error,
            leading: Icon(
              Icons.error_outline_rounded,
              size: 18,
              color: context.colors.error,
            ),
          ),
        };

        return AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: content,
          ),
        );
      },
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    super.key,
    required this.message,
    required this.color,
    required this.leading,
  });

  final String message;
  final Color color;
  final Widget leading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadii.medium),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          children: <Widget>[
            leading,
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: color, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
