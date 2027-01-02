import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/history_entry.dart';
import 'history_format_utils.dart';

/// Tonal hero card summarizing net space saved across all history entries.
class HistorySummaryCard extends StatelessWidget {
  const HistorySummaryCard({super.key, required this.entries});

  final List<HistoryEntry> entries;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;

    int totalOriginal = 0;
    int totalResult = 0;
    for (final HistoryEntry entry in entries) {
      totalOriginal += entry.originalBytes;
      totalResult += entry.resultBytes;
    }

    final int netSaved = totalOriginal - totalResult;
    final bool isSaved = netSaved > 0;
    final bool isGrew = netSaved < 0;
    final Color statusColor = isSaved
        ? colors.success
        : isGrew
        ? colors.warning
        : colors.textSecondary;

    final String label = isSaved
        ? l10n.historySummarySaved
        : isGrew
        ? l10n.historySummaryAdded
        : l10n.historySummaryBalanced;
    final String headline = netSaved == 0
        ? formatByteSize(0)
        : formatByteSize(netSaved.abs());
    final int percent = totalOriginal == 0
        ? 0
        : ((netSaved.abs() / totalOriginal) * 100).round();
    final int maxTotal = totalOriginal > totalResult
        ? totalOriginal
        : totalResult;
    final int basePart = maxTotal == 0 ? 0 : totalOriginal;
    final int excessPart = isGrew ? (totalResult - totalOriginal) : 0;
    final double ratio = totalOriginal == 0
        ? 0
        : (totalResult / totalOriginal).clamp(0.0, 1.0);
    final String countLabel = entries.length == 1
        ? l10n.historySummarySingleFile
        : l10n.historySummaryFiles(entries.length);

    final Color cardFill = isGrew
        ? colors.warning.withValues(alpha: 0.08)
        : colors.surface;
    final Color cardBorder = isGrew
        ? colors.warning.withValues(alpha: 0.25)
        : colors.borderSubtle;

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cardFill,
        borderRadius: BorderRadius.circular(AppRadii.large),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.label.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppRadii.small),
                  border: Border.all(color: colors.borderSubtle),
                ),
                child: Text(
                  countLabel,
                  style: AppTypography.label.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  headline,
                  style: AppTypography.display.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (percent > 0)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    bottom: AppSpacing.xxs + 2,
                  ),
                  child: Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadii.small),
                    ),
                    child: Text(
                      isSaved
                          ? l10n.historySavedPercent(
                              HistoryFormatUtils.formatPercent(percent),
                            )
                          : l10n.historyGrewPercent(
                              HistoryFormatUtils.formatPercent(percent),
                            ),
                      style: AppTypography.numericSmall.copyWith(
                        color: statusColor,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.small),
            child: isGrew && basePart > 0
                ? SizedBox(
                    height: 6,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Expanded(
                          flex: basePart,
                          child: ColoredBox(color: colors.primary),
                        ),
                        Expanded(
                          flex: excessPart,
                          child: ColoredBox(color: colors.warning),
                        ),
                      ],
                    ),
                  )
                : LinearProgressIndicator(
                    value: ratio,
                    minHeight: 6,
                    backgroundColor: colors.borderSubtle,
                    color: colors.primary,
                  ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '${formatByteSize(totalOriginal)} → ${formatByteSize(totalResult)}',
              style: AppTypography.numericSmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
