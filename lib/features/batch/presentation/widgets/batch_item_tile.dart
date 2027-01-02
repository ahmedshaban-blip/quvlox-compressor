import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../image_compress/domain/entities/compression_failure.dart';
import '../../domain/entities/batch_item.dart';
import '../logic/batch_export_state.dart';

/// One file in the queue with thumbnail, full-width LTR middle-truncated
/// filename (preserving extension in RTL/LTR with zero double ellipsis),
/// emphasized before→after size + savings pill, and a spacious labeled
/// Compare / Save / Share action bar for completed items.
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

  String _failureReason(AppLocalizations l10n) => switch (item.failureCode) {
    CompressionFailureCode.emptySource => l10n.failureEmpty,
    CompressionFailureCode.tooLarge => l10n.failureTooLarge,
    CompressionFailureCode.unsupportedFormat => l10n.failureUnsupportedFormat,
    _ => l10n.failureUndecodable,
  };

  Color _color(BuildContext context) => switch (item.status) {
    BatchItemStatus.failed => Theme.of(context).colorScheme.error,
    BatchItemStatus.done => context.colors.success,
    BatchItemStatus.cancelled => context.colors.warning,
    _ => context.colors.textSecondary,
  };

  static String _middleTruncate(String name, {int maxChars = 26}) {
    if (name.length <= maxChars) return name;
    final int dot = name.lastIndexOf('.');
    final String ext = dot > 0 && name.length - dot <= 5
        ? name.substring(dot)
        : '';
    final int keep = maxChars - ext.length - 1;
    if (keep <= 4) return '${name.substring(0, maxChars - 1)}…';
    final int head = (keep * 0.65).round();
    final int tail = keep - head;
    final String base = ext.isEmpty ? name : name.substring(0, dot);
    return '${base.substring(0, head)}…${base.substring(base.length - tail)}$ext';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final result = item.result;
    final bool canCompare =
        item.status == BatchItemStatus.done && result != null;
    final bool isFailed = item.status == BatchItemStatus.failed;
    final Color statusColor = _color(context);

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xs),
      child: Material(
        color: isFailed
            ? statusColor.withValues(alpha: 0.06)
            : colors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.medium),
          side: BorderSide(
            color: isFailed
                ? statusColor.withValues(alpha: 0.45)
                : colors.borderSubtle,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: canCompare ? onCompare : null,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.sm,
              AppSpacing.xs,
              AppSpacing.sm,
              AppSpacing.xxs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _LeadingThumb(
                      item: item,
                      statusColor: statusColor,
                      canCompare: canCompare,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            _middleTruncate(item.source.fileName),
                            textDirection: TextDirection.ltr,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            softWrap: false,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          if (canCompare)
                            _SizeDeltaLine(
                              originalBytes: result.originalByteSize,
                              resultBytes: result.byteSize,
                              savedBytes: result.savedBytes,
                              savedFraction: result.savedFraction,
                            )
                          else if (isFailed)
                            Text(
                              _failureReason(l10n),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: statusColor,
                              ),
                            )
                          else
                            Text(
                              _status(l10n),
                              style: textTheme.bodySmall?.copyWith(
                                color: statusColor,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (canCompare &&
                    onSave != null &&
                    onShare != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
                  Divider(height: 1, color: colors.borderSubtle),
                  const SizedBox(height: AppSpacing.xxs),
                  _CardActionBar(
                    exportStatus: exportStatus,
                    onCompare: onCompare,
                    onSave: onSave!,
                    onShare: onShare!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LeadingThumb extends StatelessWidget {
  const _LeadingThumb({
    required this.item,
    required this.statusColor,
    required this.canCompare,
  });

  final BatchItem item;
  final Color statusColor;
  final bool canCompare;

  @override
  Widget build(BuildContext context) {
    if (canCompare && item.result != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.small),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Image.memory(
            item.result!.bytes,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => Container(
              color: statusColor.withValues(alpha: 0.12),
              child: Icon(Icons.image_outlined, size: 22, color: statusColor),
            ),
          ),
        ),
      );
    }
    final IconData icon = switch (item.status) {
      BatchItemStatus.failed => Icons.broken_image_outlined,
      BatchItemStatus.cancelled => Icons.block_rounded,
      BatchItemStatus.running => Icons.hourglass_top_rounded,
      _ => Icons.schedule_rounded,
    };
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.small),
      ),
      child: Icon(icon, size: 22, color: statusColor),
    );
  }
}

class _SizeDeltaLine extends StatelessWidget {
  const _SizeDeltaLine({
    required this.originalBytes,
    required this.resultBytes,
    required this.savedBytes,
    required this.savedFraction,
  });

  final int originalBytes;
  final int resultBytes;
  final int savedBytes;
  final double savedFraction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool grew = savedBytes <= 0;
    final int percent = (savedFraction.abs() * 100).round();
    final Color badgeColor = grew ? colors.warning : colors.success;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xxs,
      children: <Widget>[
        Text(
          isolateLtr(formatByteSize(originalBytes)),
          textDirection: TextDirection.ltr,
          style: textTheme.bodySmall?.copyWith(
            color: colors.textSecondary,
            decoration: grew ? null : TextDecoration.lineThrough,
          ),
        ),
        Text(
          isolateLtr(formatByteSize(resultBytes)),
          textDirection: TextDirection.ltr,
          style: textTheme.bodySmall?.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.xs,
            vertical: 1,
          ),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadii.small),
          ),
          child: Text(
            grew ? isolateLtr('+$percent%') : isolateLtr('−$percent%'),
            textDirection: TextDirection.ltr,
            style: textTheme.labelSmall?.copyWith(
              color: badgeColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _CardActionBar extends StatelessWidget {
  const _CardActionBar({
    required this.exportStatus,
    required this.onCompare,
    required this.onSave,
    required this.onShare,
  });

  final BatchItemExportStatus exportStatus;
  final VoidCallback? onCompare;
  final VoidCallback onSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final bool isSaved = exportStatus == BatchItemExportStatus.saved;
    final bool isSaving = exportStatus == BatchItemExportStatus.saving;
    final bool isError =
        exportStatus == BatchItemExportStatus.failed ||
        exportStatus == BatchItemExportStatus.permissionDenied;

    final Color saveColor = isSaved
        ? colors.success
        : isError
        ? Theme.of(context).colorScheme.error
        : colors.textPrimary;

    final ButtonStyle actionStyle = TextButton.styleFrom(
      minimumSize: const Size(0, 34),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 0,
      ),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    return Row(
      children: <Widget>[
        Expanded(
          child: TextButton.icon(
            style: actionStyle,
            onPressed: onCompare,
            icon: Icon(
              Icons.compare_rounded,
              size: 16,
              color: colors.textPrimary,
            ),
            label: Text(
              l10n.batchCompareAction,
              maxLines: 1,
              softWrap: false,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Expanded(
          child: TextButton.icon(
            style: actionStyle,
            onPressed: isSaving ? null : onSave,
            icon: isSaving
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    isSaved
                        ? Icons.check_circle_rounded
                        : Icons.download_rounded,
                    size: 16,
                    color: saveColor,
                  ),
            label: Text(
              isSaved ? l10n.batchItemSaved : l10n.saveAction,
              maxLines: 1,
              softWrap: false,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: saveColor, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        Expanded(
          child: TextButton.icon(
            style: actionStyle,
            onPressed: onShare,
            icon: Icon(
              Icons.share_outlined,
              size: 16,
              color: colors.textPrimary,
            ),
            label: Text(
              l10n.shareAction,
              maxLines: 1,
              softWrap: false,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
