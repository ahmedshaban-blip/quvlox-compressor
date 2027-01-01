import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/video_info.dart';
import '../../domain/entities/video_preset.dart';
import '../../domain/entities/video_source.dart';

/// Sticky bottom bar holding the estimated output size (with clean LTR units)
/// and the primary video compression button.
class VideoActionFooter extends StatelessWidget {
  const VideoActionFooter({
    super.key,
    required this.info,
    required this.source,
    required this.preset,
    required this.onCompress,
  });

  final VideoInfo info;
  final VideoSource source;
  final VideoPreset preset;
  final VoidCallback onCompress;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int estimate = preset.estimatedBytes(info);
    final bool hasSavings = source.byteSize > 0 && estimate < source.byteSize;
    final bool exceedsOriginal =
        source.byteSize > 0 && estimate >= source.byteSize;
    final int savedPercent = hasSavings
        ? ((1 - (estimate / source.byteSize)) * 100).round()
        : 0;
    final String valueText = hasSavings
        ? '${formatByteSize(source.byteSize)} → ~${formatByteSize(estimate)} (−$savedPercent%)'
        : '~${formatByteSize(estimate)}';
    final Color valueColor = hasSavings
        ? context.colors.success
        : exceedsOriginal
        ? context.colors.warning
        : context.colors.textPrimary;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.colors.surfaceElevated,
        border: Border(top: BorderSide(color: context.colors.borderSubtle)),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: <Widget>[
                  Text(
                    l10n.videoEstimateLabel,
                    style: textTheme.bodySmall?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                  Text(
                    valueText,
                    textDirection: TextDirection.ltr,
                    style: textTheme.labelLarge?.copyWith(
                      color: valueColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton(
                onPressed: onCompress,
                child: Text(l10n.videoCompressAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
