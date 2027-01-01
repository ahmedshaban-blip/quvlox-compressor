import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/entities/video_info.dart';
import '../../domain/entities/video_source.dart';

/// What the file is, before anything is done to it: the name, the size, how
/// long it is, its pixels and shape, its frame rate, its bitrate and its codec.
class VideoInfoLine extends StatelessWidget {
  const VideoInfoLine({super.key, required this.info, required this.source});

  final VideoInfo info;
  final VideoSource source;

  String get _duration {
    final int totalSeconds = info.duration.inSeconds;
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  /// The width and height in their smallest whole numbers, as a person writes
  /// an aspect ratio.
  String get _aspect {
    int a = info.width;
    int b = info.height;
    while (b != 0) {
      final int t = b;
      b = a % b;
      a = t;
    }
    final int divisor = a == 0 ? 1 : a;
    return '${info.width ~/ divisor}:${info.height ~/ divisor}';
  }

  /// The numbers, in one left-to-right run: in an Arabic paragraph the bidi
  /// algorithm would otherwise print them back to front.
  String get _numbers {
    final List<String> parts = <String>[
      _duration,
      '${info.width}×${info.height}',
      _aspect,
      if (info.frameRate != null) '${info.frameRate}fps',
      if (info.bitrate != null) '${(info.bitrate! / 1000).round()} kbps',
      if (info.codec != null && info.codec!.isNotEmpty) info.codec!,
      if (source.byteSize > 0) formatByteSize(source.byteSize),
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            source.fileName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(color: context.colors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            isolateLtr(_numbers),
            textDirection: TextDirection.ltr,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
