import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/entities/source_image_info.dart';
import '../../domain/entities/compression_source.dart';

/// What the file is: its name, its size, its pixels and the format it came in.
class ImageInfoLine extends StatelessWidget {
  const ImageInfoLine({super.key, required this.source, this.info});

  final CompressionSource source;
  final SourceImageInfo? info;

  @override
  Widget build(BuildContext context) {
    final SourceImageInfo? details = info;
    final TextStyle? nameStyle = Theme.of(context).textTheme.titleSmall
        ?.copyWith(color: context.colors.textPrimary);
    final TextStyle? numberStyle = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: context.colors.textSecondary);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            source.fileName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: nameStyle,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            _numbers(details),
            // Sizes and dimensions are a left-to-right run, even in Arabic.
            textDirection: TextDirection.ltr,
            style: numberStyle,
          ),
        ],
      ),
    );
  }

  String _numbers(SourceImageInfo? details) {
    final String size = formatByteSize(source.byteSize);
    if (details == null) return isolateLtr(size);
    return isolateLtr(
      '${details.width}×${details.height} · ${details.aspectRatio} · '
      '${details.formatName} · $size',
    );
  }
}
