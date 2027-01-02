import 'package:material_ui/material_ui.dart';

import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../theme/theme_context.dart';
import '../../l10n/generated/app_localizations.dart';

enum ExportStatusKind { idle, working, saved, denied, saveFailed, shareFailed }

/// Shared localized status line for saving or sharing a finished file.
class ExportStatusLine extends StatelessWidget {
  const ExportStatusLine({super.key, required this.status});

  final ExportStatusKind status;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? message = switch (status) {
      ExportStatusKind.idle => null,
      ExportStatusKind.working => l10n.savingFile,
      ExportStatusKind.saved => l10n.savedLabel,
      ExportStatusKind.denied => l10n.saveDeniedUseShare,
      ExportStatusKind.saveFailed => l10n.saveFailedLabel,
      ExportStatusKind.shareFailed => l10n.shareFailedLabel,
    };
    if (message == null) return const SizedBox.shrink();
    final Color color = switch (status) {
      ExportStatusKind.idle => context.colors.textSecondary,
      ExportStatusKind.working => context.colors.primary,
      ExportStatusKind.saved => context.colors.success,
      ExportStatusKind.denied => context.colors.warning,
      ExportStatusKind.saveFailed || ExportStatusKind.shareFailed =>
        context.colors.error,
    };
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadii.medium),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
