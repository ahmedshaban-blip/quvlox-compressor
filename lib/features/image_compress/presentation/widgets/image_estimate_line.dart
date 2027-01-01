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

/// What the result should weigh, said as an estimate and not as a promise.
class ImageEstimateLine extends StatelessWidget {
  const ImageEstimateLine({
    super.key,
    required this.source,
    required this.info,
    required this.settings,
  });

  final CompressionSource source;
  final SourceImageInfo? info;
  final ImageCompressionSettings settings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SourceImageInfo? details = info;
    final TextStyle? style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: context.colors.textSecondary);
    if (details == null) return const SizedBox.shrink();

    if (settings.format == ImageFormat.png) {
      // PNG keeps every pixel, so a number here would be a guess dressed up as
      // a fact.
      return Padding(
        padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
        child: Text(l10n.imagePngNote, style: style),
      );
    }

    final int width =
        settings.maxDimension == null || details.width <= settings.maxDimension!
        ? details.width
        : settings.maxDimension!;
    final int height =
        settings.maxDimension == null ||
            details.height <= settings.maxDimension!
        ? details.height
        : settings.maxDimension!;
    final int modelled = estimateJpegBytes(
      width: width,
      height: height,
      quality: settings.quality,
    );
    // When the model asks for more than the file already weighs, the file is
    // the ceiling, and the line says "at most" rather than pretending to know.
    final bool capped = modelled >= source.byteSize;
    final int estimate = capped ? source.byteSize : modelled;
    final String size = isolateLtr(formatByteSize(estimate));
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
      child: Text(
        capped ? l10n.imageEstimateAtMost(size) : l10n.imageEstimate(size),
        style: style,
      ),
    );
  }
}
