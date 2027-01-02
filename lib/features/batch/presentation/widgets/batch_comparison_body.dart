import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/image_comparison.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/batch_item.dart';
import '../logic/batch_export_state.dart';

/// Full before/after comparison body for one completed batch image.
class BatchComparisonBody extends StatelessWidget {
  const BatchComparisonBody({
    super.key,
    required this.item,
    required this.exportStatus,
    required this.onSave,
    required this.onShare,
  });

  final BatchItem item;
  final BatchItemExportStatus exportStatus;
  final VoidCallback onSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final result = item.result!;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final colors = context.colors;
    final bool grew = result.savedBytes <= 0;
    final int percent = (result.savedFraction.abs() * 100).round();
    final Color statusColor = grew ? colors.warning : colors.success;
    final double aspectRatio = result.height == 0
        ? 1
        : result.width / result.height;

    return Column(
      children: <Widget>[
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.surfaceElevated,
                    borderRadius: BorderRadius.circular(AppRadii.large),
                    border: Border.all(
                      color: grew ? statusColor : colors.borderSubtle,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        item.source.fileName,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        grew
                            ? l10n.resultGrew
                            : l10n.resultSaved(isolateLtr('$percent%')),
                        style: textTheme.bodyMedium?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        isolateLtr(
                          '${formatByteSize(result.originalByteSize)} → ${formatByteSize(result.byteSize)}  ·  ${result.width} × ${result.height}',
                        ),
                        textDirection: TextDirection.ltr,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: Center(
                    child: ImageComparison(
                      original: item.source.bytes,
                      result: result.bytes,
                      aspectRatio: aspectRatio,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.imageComparisonHint,
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        _ComparisonFooter(
          exportStatus: exportStatus,
          onSave: onSave,
          onShare: onShare,
        ),
      ],
    );
  }
}

class _ComparisonFooter extends StatelessWidget {
  const _ComparisonFooter({
    required this.exportStatus,
    required this.onSave,
    required this.onShare,
  });

  final BatchItemExportStatus exportStatus;
  final VoidCallback onSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    String? statusText;
    Color statusColor = colors.textSecondary;
    if (exportStatus == BatchItemExportStatus.saved) {
      statusText = l10n.savedLabel;
      statusColor = colors.success;
    } else if (exportStatus == BatchItemExportStatus.permissionDenied) {
      statusText = l10n.saveDeniedUseShare;
      statusColor = Theme.of(context).colorScheme.error;
    } else if (exportStatus == BatchItemExportStatus.failed) {
      statusText = l10n.saveFailedLabel;
      statusColor = Theme.of(context).colorScheme.error;
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        border: Border(top: BorderSide(color: colors.borderSubtle)),
      ),
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (statusText != null) ...<Widget>[
            Text(
              statusText,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: statusColor),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton.icon(
                  onPressed: exportStatus == BatchItemExportStatus.saving
                      ? null
                      : onSave,
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(
                    exportStatus == BatchItemExportStatus.saved
                        ? l10n.batchItemSaved
                        : l10n.saveAction,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onShare,
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: Text(l10n.shareAction),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
