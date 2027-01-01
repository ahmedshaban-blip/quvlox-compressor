import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/entities/compression_source.dart';
import '../../domain/entities/source_image_info.dart';

/// Balanced horizontal summary of the picked image: thumbnail on the start
/// side, filename and clean metadata beside it (no dead horizontal void).
class CompressHeroCard extends StatelessWidget {
  const CompressHeroCard({super.key, required this.source, this.info});

  final CompressionSource source;
  final SourceImageInfo? info;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: context.colors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadii.large),
        border: Border.all(color: context.colors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.medium),
            child: Container(
              width: 72,
              height: 72,
              color: context.colors.surface,
              child: Image.memory(
                source.bytes,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => Icon(
                  Icons.image_outlined,
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  source.fileName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    color: context.colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  _metadataLine(source, info),
                  textDirection: TextDirection.ltr,
                  style: textTheme.bodySmall?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _metadataLine(CompressionSource source, SourceImageInfo? details) {
    final String size = formatByteSize(source.byteSize);
    if (details == null) return isolateLtr(size);
    final String ratio = details.aspectRatio;
    final List<String> parts = ratio.split(':');
    final int? rw = parts.length == 2 ? int.tryParse(parts[0]) : null;
    final int? rh = parts.length == 2 ? int.tryParse(parts[1]) : null;
    final bool readableRatio = rw != null && rh != null && rw <= 21 && rh <= 21;
    final String text = readableRatio
        ? '${details.width}×${details.height} · $ratio · ${details.formatName} · $size'
        : '${details.width}×${details.height} · ${details.formatName} · $size';
    return isolateLtr(text);
  }
}
