import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/batch_summary.dart';
import '../logic/batch_export_state.dart';

/// Displays the finished or cancelled summary, Save All button, and export
/// progress/feedback.
class BatchSummaryHeader extends StatelessWidget {
  const BatchSummaryHeader({
    super.key,
    required this.summary,
    required this.cancelled,
    required this.exportState,
    required this.onSaveAll,
  });

  final BatchSummary summary;
  final bool cancelled;
  final BatchExportState exportState;
  final VoidCallback onSaveAll;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final colors = context.colors;
    final bool canSaveAll = summary.succeeded > 0 && !exportState.isSavingAll;
    final String countsText = cancelled
        ? l10n.batchCountsWithCancelled(
            isolateLtr('${summary.succeeded}'),
            isolateLtr('${summary.failed}'),
            isolateLtr('${summary.cancelled}'),
          )
        : l10n.batchCounts(
            isolateLtr('${summary.succeeded}'),
            isolateLtr('${summary.failed}'),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: colors.surfaceElevated,
            borderRadius: BorderRadius.circular(AppRadii.large),
            border: Border.all(
              color: cancelled ? colors.warning : colors.borderSubtle,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (cancelled) ...<Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.stop_circle_outlined,
                      size: 18,
                      color: colors.warning,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      l10n.batchCancelledTitle,
                      style: textTheme.titleSmall?.copyWith(
                        color: colors.warning,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
              Text(
                l10n.batchSaved(isolateLtr(formatByteSize(summary.savedBytes))),
                style: textTheme.headlineSmall?.copyWith(color: colors.primary),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                countsText,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              if (summary.succeeded > 0) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: canSaveAll ? onSaveAll : null,
                  icon: exportState.isSavingAll
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download_rounded, size: 18),
                  label: Text(
                    exportState.isSavingAll
                        ? l10n.batchSavingAllProgress(
                            isolateLtr('${exportState.saveAllCurrent}'),
                            isolateLtr('${exportState.saveAllTotal}'),
                          )
                        : l10n.batchSaveAllAction,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                _ExportFeedback(exportState: exportState),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.batchCompareHint,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ExportFeedback extends StatelessWidget {
  const _ExportFeedback({required this.exportState});

  final BatchExportState exportState;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    String? message;
    Color color = colors.textSecondary;

    if (exportState.permissionDenied) {
      message = l10n.saveDeniedUseShare;
      color = Theme.of(context).colorScheme.error;
    } else if (exportState.lastShareFailed) {
      message = l10n.shareFailedLabel;
      color = Theme.of(context).colorScheme.error;
    } else if (exportState.hasCompletedSaveAll &&
        exportState.saveAllTotal == 0 &&
        exportState.skippedCount > 0) {
      message = l10n.batchAllAlreadySaved;
      color = colors.success;
    } else if (exportState.hasCompletedSaveAll) {
      message = l10n.batchSaveAllDone(
        isolateLtr('${exportState.savedCount}'),
        isolateLtr('${exportState.failedCount}'),
      );
      color = exportState.failedCount > 0 ? colors.warning : colors.success;
    }

    if (message == null) return const SizedBox.shrink();
    return Text(
      message,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
    );
  }
}
