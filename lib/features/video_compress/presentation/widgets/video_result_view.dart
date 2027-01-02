import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../media_pick/domain/entities/media_pick_failure.dart';
import '../../../media_pick/domain/entities/picked_media.dart';
import '../../../media_pick/domain/services/media_picker.dart';
import '../../../media_pick/presentation/logic/pick_failure_message.dart';
import '../../../image_compress/presentation/widgets/export_status_line.dart';
import '../../../result/presentation/logic/result_export_cubit.dart';
import '../../domain/entities/compressed_video.dart';
import '../../domain/entities/video_source.dart';
import '../logic/video_compress_cubit.dart';
import 'video_comparison.dart';
import 'video_surface.dart';

/// Polished video compression result screen: semantic summary card, playable
/// before/after comparison, and sticky Save/Share/Another footer with banner.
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
    final int percent = (result.savedFraction * 100).round();
    final bool grew = result.savedBytes <= 0;
    final int grewPercent = result.originalByteSize == 0
        ? 0
        : (((result.byteSize - result.originalByteSize) /
                      result.originalByteSize) *
                  100)
              .round();
    final Color statusColor = grew
        ? context.colors.warning
        : context.colors.success;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.all(AppSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: context.colors.surfaceElevated,
                        borderRadius: BorderRadius.circular(AppRadii.large),
                        border: Border.all(
                          color: grew
                              ? statusColor
                              : context.colors.borderSubtle,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Icon(
                                grew
                                    ? Icons.warning_amber_rounded
                                    : Icons.check_circle_outline_rounded,
                                size: 22,
                                color: statusColor,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  grew
                                      ? l10n.resultGrew
                                      : l10n.resultSaved(
                                          isolateLtr('$percent%'),
                                        ),
                                  style: textTheme.titleSmall?.copyWith(
                                    color: statusColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Container(
                                padding: const EdgeInsetsDirectional.symmetric(
                                  horizontal: AppSpacing.xs,
                                  vertical: AppSpacing.xxs,
                                ),
                                decoration: BoxDecoration(
                                  color: context.colors.surface,
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.small,
                                  ),
                                  border: Border.all(color: statusColor),
                                ),
                                child: Text(
                                  grew
                                      ? isolateLtr('+$grewPercent%')
                                      : isolateLtr('−$percent%'),
                                  textDirection: TextDirection.ltr,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: statusColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xxs,
                            children: <Widget>[
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xxs,
                                children: <Widget>[
                                  Text(
                                    '${l10n.beforeLabel} ',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: context.colors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    formatByteSize(result.originalByteSize),
                                    textDirection: TextDirection.ltr,
                                    style: textTheme.labelLarge?.copyWith(
                                      color: context.colors.textSecondary,
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 14,
                                    color: context.colors.textSecondary,
                                  ),
                                  Text(
                                    '${l10n.afterLabel} ',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: context.colors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    formatByteSize(result.byteSize),
                                    textDirection: TextDirection.ltr,
                                    style: textTheme.labelLarge?.copyWith(
                                      color: context.colors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '${result.width} × ${result.height}',
                                textDirection: TextDirection.ltr,
                                style: textTheme.bodySmall?.copyWith(
                                  color: context.colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    VideoComparison(
                      originalSize: result.originalByteSize,
                      compressedSize: result.byteSize,
                      originalSurface: VideoSurface(
                        path: source.path,
                        bytes: source.bytes,
                      ),
                      compressedSurface: VideoSurface(
                        path: result.path,
                        bytes: result.bytes,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Container(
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
                children: <Widget>[
                  const ExportStatusLine(),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () =>
                              context.read<ResultExportCubit>().saveVideo(
                                fileName: '$fileName-compressed.mp4',
                                path: result.path,
                                bytes: result.bytes,
                              ),
                          icon: const Icon(Icons.download_rounded, size: 18),
                          label: Text(l10n.saveAction),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              context.read<ResultExportCubit>().shareVideo(
                                fileName: '$fileName-compressed.mp4',
                                path: result.path,
                                bytes: result.bytes,
                              ),
                          icon: const Icon(Icons.share_outlined, size: 18),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(48, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppRadii.medium,
                              ),
                            ),
                            side: BorderSide(
                              color: context.colors.borderSubtle,
                            ),
                            foregroundColor: context.colors.textPrimary,
                          ),
                          label: Text(l10n.shareAction),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  TextButton(
                    onPressed: () => _pickAnother(context),
                    child: Text(l10n.videoAnother),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
