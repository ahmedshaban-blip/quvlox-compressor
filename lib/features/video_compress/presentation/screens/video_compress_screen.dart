import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../media_pick/domain/entities/media_pick_failure.dart';
import '../../../media_pick/domain/entities/picked_media.dart';
import '../../../media_pick/domain/services/media_picker.dart';
import '../../../media_pick/presentation/logic/pick_failure_message.dart';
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

/// One video: read it, choose settings, run it, see what came out.
class VideoCompressScreen extends StatelessWidget {
  const VideoCompressScreen({super.key});

  Future<void> _pickAnother(BuildContext context) async {
    try {
      final PickedMedia? media = await RepositoryProvider.of<MediaPicker>(
        context,
      ).pickVideo();
      if (media == null || !context.mounted) return;
      context.read<VideoCompressCubit>().choose(
        VideoSource(
          fileName: media.fileName,
          path: media.path,
          bytes: media.path == null ? media.bytes : null,
        ),
      );
    } on MediaPickFailure catch (failure) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            pickFailureMessage(AppLocalizations.of(context), failure.code),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: BlocBuilder<VideoCompressCubit, VideoCompressState>(
          buildWhen: (VideoCompressState previous, VideoCompressState next) =>
              (previous is VideoDone) != (next is VideoDone),
          builder: (BuildContext context, VideoCompressState state) {
            return Text(
              state is VideoDone ? l10n.resultTitle : l10n.videoTitle,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: context.colors.textPrimary),
            );
          },
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: context.colors.borderSubtle,
          ),
        ),
      ),
      body: SafeArea(
        child: BlocBuilder<VideoCompressCubit, VideoCompressState>(
          builder: (BuildContext context, VideoCompressState state) {
            return switch (state) {
              VideoIdle() => const SizedBox.shrink(),
              VideoProbing() => _StatusCard(
                icon: Icons.movie_filter_outlined,
                message: l10n.videoProbing,
                loading: true,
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
              VideoFailed(:final VideoFailureCode code) => _StatusCard(
                icon: Icons.error_outline_rounded,
                message: videoFailureMessage(l10n, code),
                isError: true,
                actionLabel: l10n.videoAnother,
                onAction: () => _pickAnother(context),
              ),
            };
          },
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.message,
    this.loading = false,
    this.isError = false,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final bool loading;
  final bool isError;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final Color accent = isError
        ? context.colors.error
        : context.colors.primary;
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: context.colors.surfaceElevated,
              borderRadius: BorderRadius.circular(AppRadii.large),
              border: Border.all(
                color: isError ? accent : context.colors.borderSubtle,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 36, color: accent),
                const SizedBox(height: AppSpacing.md),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: isError ? accent : context.colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (loading) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.small),
                    child: LinearProgressIndicator(
                      minHeight: 6,
                      color: context.colors.primary,
                      backgroundColor: context.colors.disabledBackground,
                    ),
                  ),
                ],
                if (actionLabel != null && onAction != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  OutlinedButton(
                    onPressed: onAction,
                    child: Text(actionLabel!),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
