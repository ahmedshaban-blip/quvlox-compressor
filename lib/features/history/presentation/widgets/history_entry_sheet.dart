import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/history_entry.dart';
import 'history_format_utils.dart';

/// Modal bottom sheet showing full metadata for one compressed history item.
class HistoryEntrySheet extends StatelessWidget {
  const HistoryEntrySheet({super.key, required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final int deltaPercent = (entry.savedFraction * 100).round();
    final bool isSaved = entry.savedBytes > 0;
    final bool isGrew = entry.savedBytes < 0;
    final Color statusColor = isSaved
        ? colors.success
        : isGrew
        ? colors.warning
        : colors.textSecondary;

    final String deltaLabel = isSaved
        ? l10n.historySpaceSaved
        : isGrew
        ? l10n.historySpaceAdded
        : l10n.historySameSize;
    final String deltaValue = entry.savedBytes == 0
        ? formatByteSize(0)
        : '${formatByteSize(entry.savedBytes.abs())} '
              '(${HistoryFormatUtils.formatPercent(deltaPercent.abs())})';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.historyDetailsTitle,
              style: AppTypography.title.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.xs),
            Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(
                entry.fileName,
                style: AppTypography.label.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppRadii.medium),
                border: Border.all(color: statusColor.withValues(alpha: 0.24)),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      deltaLabel,
                      style: AppTypography.label.copyWith(color: statusColor),
                    ),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      deltaValue,
                      style: AppTypography.numeric.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _DetailRow(
              label: l10n.historyOriginalSize,
              value: formatByteSize(entry.originalBytes),
              ltrValue: true,
            ),
            _DetailRow(
              label: l10n.historyResultSize,
              value: formatByteSize(entry.resultBytes),
              ltrValue: true,
            ),
            if (entry.width > 0 && entry.height > 0)
              _DetailRow(
                label: l10n.historyDimensions,
                value: '${entry.width} × ${entry.height}',
                ltrValue: true,
              ),
            _DetailRow(
              label: l10n.historyDate,
              value: HistoryFormatUtils.formatTimestamp(entry.createdAt, l10n),
              ltrValue: false,
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.medium),
                  ),
                ),
                child: Text(l10n.historyClose),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    required this.ltrValue,
  });

  final String label;
  final String value;
  final bool ltrValue;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final Widget valueWidget = Text(
      value,
      style: AppTypography.numericSmall.copyWith(color: colors.textPrimary),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: AppTypography.label.copyWith(color: colors.textSecondary),
            ),
          ),
          if (ltrValue)
            Directionality(textDirection: TextDirection.ltr, child: valueWidget)
          else
            valueWidget,
        ],
      ),
    );
  }
}
