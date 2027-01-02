import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/history_entry.dart';
import 'history_format_utils.dart';

/// One past compression rendered as a clean tonal card with a format badge,
/// LTR-safe middle-truncated filename, size chip, and semantic savings pill.
class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.entry, this.onTap});

  final HistoryEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final bool isVideo = HistoryFormatUtils.isVideo(entry.fileName);
    final int deltaPercent = (entry.savedFraction * 100).round();
    final bool isSaved = deltaPercent > 0;
    final bool isGrew = deltaPercent < 0;

    final Color badgeColor = isSaved
        ? colors.success
        : isGrew
        ? colors.warning
        : colors.textSecondary;
    final String badgeText = isSaved
        ? l10n.historySavedPercent(
            HistoryFormatUtils.formatPercent(deltaPercent),
          )
        : isGrew
        ? l10n.historyGrewPercent(
            HistoryFormatUtils.formatPercent(deltaPercent.abs()),
          )
        : l10n.historySameSize;

    final Color typeColor = isVideo ? colors.accent : colors.primary;

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: Material(
        color: colors.surfaceSubtle,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.large),
          side: BorderSide(color: colors.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _FormatBadge(isVideo: isVideo, color: typeColor),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                entry.fileName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign:
                                    Directionality.of(context) ==
                                        TextDirection.rtl
                                    ? TextAlign.right
                                    : TextAlign.left,
                                style: AppTypography.body.copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ),
                          if (onTap != null) ...<Widget>[
                            const SizedBox(width: AppSpacing.xxs),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: colors.textSecondary,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    '${formatByteSize(entry.originalBytes)} → '
                                    '${formatByteSize(entry.resultBytes)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.numericSmall.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  HistoryFormatUtils.formatTimestamp(
                                    entry.createdAt,
                                    l10n,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.label.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Container(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: AppSpacing.xs,
                              vertical: AppSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(
                                AppRadii.small,
                              ),
                            ),
                            child: Text(
                              badgeText,
                              style: AppTypography.numericSmall.copyWith(
                                color: badgeColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FormatBadge extends StatelessWidget {
  const _FormatBadge({required this.isVideo, required this.color});

  final bool isVideo;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSpacing.xxl,
      height: AppSpacing.xxl,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadii.medium),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Center(
        child: Icon(
          isVideo ? Icons.videocam_outlined : Icons.image_outlined,
          size: 22,
          color: color,
        ),
      ),
    );
  }
}
