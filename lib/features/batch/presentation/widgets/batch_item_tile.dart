import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/batch_item.dart';
import '../logic/batch_export_state.dart';

/// One file in the queue: name, status, size delta, tap-to-compare, and
/// compact Save/Share actions when done.
class BatchItemTile extends StatelessWidget {
  const BatchItemTile({
    super.key,
    required this.item,
    this.exportStatus = BatchItemExportStatus.idle,
    this.onCompare,
    this.onSave,
    this.onShare,
  });

  final BatchItem item;
  final BatchItemExportStatus exportStatus;
  final VoidCallback? onCompare;
  final VoidCallback? onSave;
  final VoidCallback? onShare;

  String _status(AppLocalizations l10n) => switch (item.status) {
    BatchItemStatus.waiting => l10n.batchItemWaiting,
    BatchItemStatus.running => l10n.batchItemRunning,
    BatchItemStatus.done => l10n.batchItemDone,
    BatchItemStatus.failed => l10n.batchItemFailed,
    BatchItemStatus.cancelled => l10n.batchItemCancelled,
  };

  Color _color(BuildContext context) => switch (item.status) {
    BatchItemStatus.failed => Theme.of(context).colorScheme.error,
    BatchItemStatus.done => context.colors.primary,
    BatchItemStatus.cancelled => context.colors.warning,
    _ => context.colors.textSecondary,
  };

  IconData get _icon => switch (item.status) {
    BatchItemStatus.waiting => Icons.schedule,
    BatchItemStatus.running => Icons.hourglass_top,
    BatchItemStatus.done => Icons.check_circle_outline,
    BatchItemStatus.failed => Icons.error_outline,
    BatchItemStatus.cancelled => Icons.block_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final result = item.result;
    final bool canCompare =
        item.status == BatchItemStatus.done && result != null;
    final Color statusColor = _color(context);

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.medium),
          side: BorderSide(color: colors.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: canCompare ? onCompare : null,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: <Widget>[
                Icon(_icon, size: 18, color: statusColor),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        item.source.fileName,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      if (canCompare)
                        Text(
                          isolateLtr(
                            '${formatByteSize(result.originalByteSize)} → ${formatByteSize(result.byteSize)}',
                          ),
                          textDirection: TextDirection.ltr,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                if (canCompare && onSave != null && onShare != null)
                  _ItemActions(
                    exportStatus: exportStatus,
                    onSave: onSave!,
                    onShare: onShare!,
                    onCompare: onCompare,
                  )
                else
                  Text(
                    _status(l10n),
                    style: textTheme.bodySmall?.copyWith(color: statusColor),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemActions extends StatelessWidget {
  const _ItemActions({
    required this.exportStatus,
    required this.onSave,
    required this.onShare,
    this.onCompare,
  });

  final BatchItemExportStatus exportStatus;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback? onCompare;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;

    final Widget saveIcon = switch (exportStatus) {
      BatchItemExportStatus.saving => const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      BatchItemExportStatus.saved => Icon(
        Icons.check_rounded,
        size: 18,
        color: colors.success,
      ),
      BatchItemExportStatus.failed ||
      BatchItemExportStatus.permissionDenied => Icon(
        Icons.error_outline_rounded,
        size: 18,
        color: Theme.of(context).colorScheme.error,
      ),
      _ => Icon(Icons.download_rounded, size: 18, color: colors.textPrimary),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: exportStatus == BatchItemExportStatus.saved
              ? l10n.batchItemSaved
              : l10n.saveAction,
          onPressed: exportStatus == BatchItemExportStatus.saving
              ? null
              : onSave,
          icon: saveIcon,
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: l10n.shareAction,
          onPressed: onShare,
          icon: Icon(Icons.share_outlined, size: 18, color: colors.textPrimary),
        ),
        if (onCompare != null)
          Icon(Icons.compare_rounded, size: 18, color: colors.textSecondary),
      ],
    );
  }
}
