import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/batch_summary.dart';
import '../logic/batch_export_state.dart';

/// Hero summary card for a finished or cancelled batch with prominent savings
/// figure, percentage badge, total before/after size, semantic count chips, and
/// full-width Save All CTA.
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
    final bool grew = summary.savedBytes <= 0 && summary.succeeded > 0;
    final int percent = (summary.savedFraction.abs() * 100).round();
    final Color accent = grew ? colors.warning : colors.success;
    final String deltaText = grew
        ? isolateLtr('+$percent%')
        : isolateLtr('−$percent%');

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadii.large),
        border: Border.all(
          color: cancelled ? colors.warning : colors.borderSubtle,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.batchSaved(
                        isolateLtr(formatByteSize(summary.savedBytes)),
                      ),
                      style: textTheme.headlineMedium?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (summary.succeeded > 0) ...<Widget>[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        isolateLtr(
                          '${formatByteSize(summary.originalBytes)} → ${formatByteSize(summary.resultBytes)}',
                        ),
                        textDirection: TextDirection.ltr,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (summary.succeeded > 0)
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadii.large),
                    border: Border.all(color: accent.withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    deltaText,
                    textDirection: TextDirection.ltr,
                    style: textTheme.labelLarge?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _CountChipsRow(summary: summary, cancelled: cancelled),
          if (summary.succeeded > 0) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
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
                      : l10n.batchSaveAllCount(
                          isolateLtr('${summary.succeeded}'),
                        ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            _ExportFeedback(exportState: exportState),
            Text(
              l10n.batchCompareHint,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

class _CountChipsRow extends StatelessWidget {
  const _CountChipsRow({required this.summary, required this.cancelled});

  final BatchSummary summary;
  final bool cancelled;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final errorColor = Theme.of(context).colorScheme.error;

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xxs,
      children: <Widget>[
        _StatusChip(
          icon: Icons.check_circle_outline_rounded,
          label: '${isolateLtr('${summary.succeeded}')} ${l10n.batchItemDone}',
          color: colors.success,
        ),
        if (summary.failed > 0)
          _StatusChip(
            icon: Icons.error_outline_rounded,
            label: '${isolateLtr('${summary.failed}')} ${l10n.batchItemFailed}',
            color: errorColor,
          ),
        if (cancelled && summary.cancelled > 0)
          _StatusChip(
            icon: Icons.block_rounded,
            label:
                '${isolateLtr('${summary.cancelled}')} ${l10n.batchItemCancelled}',
            color: colors.warning,
          ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadii.small),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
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
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xs),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
      ),
    );
  }
}
