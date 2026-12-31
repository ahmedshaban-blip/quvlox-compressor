import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/entities/video_info.dart';

/// Duration, resolution and codec in one line, as numbers, left to right.
class VideoInfoLine extends StatelessWidget {
  const VideoInfoLine({super.key, required this.info});

  final VideoInfo info;

  String get _duration {
    final int totalSeconds = info.duration.inSeconds;
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final String codec = info.codec == null ? '' : ' · ${info.codec}';
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.lg),
      child: Text(
        '$_duration · ${info.width}×${info.height}$codec',
        // Numbers and the separators around them are a left-to-right run.
        textDirection: TextDirection.ltr,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: context.colors.textSecondary),
      ),
    );
  }
}
