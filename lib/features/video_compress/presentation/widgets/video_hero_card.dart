import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/entities/video_info.dart';
import '../../domain/entities/video_source.dart';

/// Balanced horizontal summary of the picked video: rounded video icon badge,
/// bold filename, and clean LTR metadata including original file size.
class VideoHeroCard extends StatelessWidget {
  const VideoHeroCard({super.key, required this.info, required this.source});

  final VideoInfo info;
  final VideoSource source;

  String get _duration {
    final int totalSeconds = info.duration.inSeconds;
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  String get _metadataLine {
    final List<String> parts = <String>[
      _duration,
      '${info.width}×${info.height}',
      if (info.frameRate != null) '${info.frameRate} fps',
      if (info.bitrate != null) '${(info.bitrate! / 1000).round()} kbps',
      if (source.byteSize > 0) formatByteSize(source.byteSize),
    ];
    return isolateLtr(parts.join(' · '));
  }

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
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(AppRadii.medium),
              border: Border.all(color: context.colors.borderSubtle),
            ),
            child: Icon(
              Icons.videocam_outlined,
              size: 28,
              color: context.colors.primary,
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
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  _metadataLine,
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
}
