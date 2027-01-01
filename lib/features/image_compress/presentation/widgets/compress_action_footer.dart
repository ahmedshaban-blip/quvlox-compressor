import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/compression_source.dart';
import '../../domain/entities/image_compression_settings.dart';
import '../../domain/entities/image_format.dart';
import '../../domain/entities/source_image_info.dart';
import '../../domain/services/image_size_estimate.dart';

/// Sticky bottom bar holding the estimated output size and the primary CTA so
/// both remain immediately reachable above the fold.
class CompressActionFooter extends StatelessWidget {
  const CompressActionFooter({
    super.key,
    required this.source,
    required this.info,
    required this.settings,
    required this.onCompress,
  });

  final CompressionSource source;
  final SourceImageInfo? info;
  final ImageCompressionSettings settings;
  final VoidCallback onCompress;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final _Estimate readout = _computeEstimate(l10n);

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
              if (readout.value != null) ...<Widget>[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: <Widget>[
                    Text(
                      l10n.estimateLabel,
                      style: textTheme.bodySmall?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (readout.prefix != null) ...<Widget>[
                          Text(
                            readout.prefix!,
                            style: textTheme.labelLarge?.copyWith(
                              color: readout.isSaving
                                  ? context.colors.success
                                  : context.colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xxs),
                        ],
                        Text(
                          readout.value!,
                          textDirection: TextDirection.ltr,
                          style: textTheme.labelLarge?.copyWith(
                            color: readout.isSaving
                                ? context.colors.success
                                : context.colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (readout.note != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    readout.note!,
                    style: textTheme.bodySmall?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
              ],
              FilledButton(
                onPressed: onCompress,
                child: Text(l10n.compressAction),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _Estimate _computeEstimate(AppLocalizations l10n) {
    final SourceImageInfo? details = info;
    if (details == null) return const _Estimate();
    if (settings.format == ImageFormat.png) {
      return _Estimate(value: 'PNG', note: l10n.imagePngNote);
    }
    final int width =
        settings.customWidth ??
        (settings.percent != null
            ? (details.width * settings.percent! / 100).round()
            : (settings.maxDimension == null ||
                      details.width <= settings.maxDimension!
                  ? details.width
                  : settings.maxDimension!));
    final int height =
        settings.customHeight ??
        (settings.percent != null
            ? (details.height * settings.percent! / 100).round()
            : (settings.maxDimension == null ||
                      details.height <= settings.maxDimension!
                  ? details.height
                  : settings.maxDimension!));
    final int modelled = estimateJpegBytes(
      width: width,
      height: height,
      quality: settings.quality,
    );
    final bool capped = modelled >= source.byteSize;
    final int estimate = capped ? source.byteSize : modelled;
    final String size = isolateLtr(formatByteSize(estimate));
    if (capped) {
      final String full = l10n.imageEstimateAtMost(size);
      final String prefix = full
          .replaceAll(size, '')
          .replaceAll('\u200F', '')
          .trim();
      return _Estimate(
        prefix: prefix.isEmpty ? null : prefix,
        value: formatByteSize(estimate),
        note: l10n.estimateUnchanged,
      );
    }
    final int saved = ((1 - (estimate / source.byteSize)) * 100).round();
    final String orig = formatByteSize(source.byteSize);
    return _Estimate(
      value: '$orig → ${formatByteSize(estimate)} (−$saved%)',
      isSaving: saved > 0,
    );
  }
}

class _Estimate {
  const _Estimate({this.prefix, this.value, this.note, this.isSaving = false});

  final String? prefix;
  final String? value;
  final String? note;
  final bool isSaving;
}
