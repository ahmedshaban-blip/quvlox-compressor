import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../image_compress/presentation/widgets/export_status_line.dart';
import '../../../result/presentation/logic/result_export_cubit.dart';
import '../../domain/entities/compressed_video.dart';
import '../../domain/entities/video_source.dart';
import '../logic/video_compress_cubit.dart';
import 'video_comparison.dart';
import 'video_surface.dart';

/// What came out of the video compression.
class VideoResultView extends StatelessWidget {
  const VideoResultView({
    super.key,
    required this.source,
    required this.fileName,
    required this.result,
  });

  final VideoSource source;
  final String fileName;
  final CompressedVideo result;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int percent = (result.savedFraction * 100).round();
    final bool grew = result.savedBytes <= 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          grew ? l10n.resultGrew : l10n.resultSaved(isolateLtr('$percent%')),
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: context.colors.primary),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${result.width} × ${result.height}',
          textDirection: TextDirection.ltr,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        VideoComparison(
          originalSize: result.originalByteSize,
          compressedSize: result.byteSize,
          originalSurface: VideoSurface(path: source.path, bytes: source.bytes),
          compressedSurface: VideoSurface(
            path: result.path,
            bytes: result.bytes,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: <Widget>[
            FilledButton(
              onPressed: () => context.read<ResultExportCubit>().saveVideo(
                fileName: '$fileName-compressed.mp4',
                path: result.path,
                bytes: result.bytes,
              ),
              child: Text(l10n.saveAction),
            ),
            const SizedBox(width: AppSpacing.sm),
            OutlinedButton(
              onPressed: () => context.read<ResultExportCubit>().shareVideo(
                fileName: '$fileName-compressed.mp4',
                path: result.path,
                bytes: result.bytes,
              ),
              child: Text(l10n.shareAction),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        const ExportStatusLine(),
        const SizedBox(height: AppSpacing.lg),
        TextButton(
          onPressed: context.read<VideoCompressCubit>().reset,
          child: Text(l10n.videoAnother),
        ),
      ],
    );
  }
}
