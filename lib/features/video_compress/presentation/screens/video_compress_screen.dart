import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/compressed_video.dart';
import '../../domain/entities/video_compression_settings.dart';
import '../../domain/entities/video_info.dart';
import '../../domain/entities/video_source.dart';
import '../../domain/services/video_compressor.dart';
import '../logic/video_compress_cubit.dart';
import '../logic/video_compress_state.dart';
import '../logic/video_failure_message.dart';
import '../widgets/video_controls.dart';
import '../widgets/video_progress_view.dart';
import '../widgets/video_result_view.dart';

/// One video: read it, choose a preset, run it, see what came out.
class VideoCompressScreen extends StatelessWidget {
  const VideoCompressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        surfaceTintColor: context.colors.background,
        title: Text(
          l10n.videoTitle,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: context.colors.textPrimary),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: BlocBuilder<VideoCompressCubit, VideoCompressState>(
            builder: (BuildContext context, VideoCompressState state) {
              return switch (state) {
                VideoIdle() => const SizedBox.shrink(),
                VideoProbing() => Text(
                  l10n.videoProbing,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: context.colors.textSecondary),
                ),
                VideoReady(
                  :final VideoSource source,
                  :final VideoInfo info,
                  :final VideoCompressionSettings settings,
                  :final bool interrupted,
                ) =>
                  VideoControls(
                    info: info,
                    settings: settings,
                    source: source,
                    interrupted: interrupted,
                  ),
                VideoRunning(:final double progress) => VideoProgressView(
                  progress: progress,
                ),
                VideoDone(
                  :final VideoSource source,
                  :final CompressedVideo result,
                ) =>
                  VideoResultView(
                    source: source,
                    fileName: source.baseName,
                    result: result,
                  ),
                VideoFailed(:final VideoFailureCode code) => Text(
                  videoFailureMessage(l10n, code),
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: Theme.of(context).colorScheme.error),
                ),
              };
            },
          ),
        ),
      ),
    );
  }
}
