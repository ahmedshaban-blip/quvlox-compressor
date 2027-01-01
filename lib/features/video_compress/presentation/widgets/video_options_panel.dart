import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/choice_row.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/video_compression_settings.dart';
import '../../domain/entities/video_options.dart';

/// Everything beyond the preset: how big, what shape, how smooth, which codec,
/// what happens to the sound, and an optional size to hit.
class VideoOptionsPanel extends StatelessWidget {
  const VideoOptionsPanel({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  final VideoCompressionSettings settings;
  final ValueChanged<VideoCompressionSettings> onChanged;

  void _apply(VideoOptions options) =>
      onChanged(settings.copyWith(options: options));

  String _resolution(AppLocalizations l10n, VideoResolution value) =>
      switch (value) {
        VideoResolution.original => l10n.resolutionOriginal,
        VideoResolution.p1080 => isolateLtr('1080p'),
        VideoResolution.p720 => isolateLtr('720p'),
        VideoResolution.p480 => isolateLtr('480p'),
        VideoResolution.p360 => isolateLtr('360p'),
        VideoResolution.custom => l10n.resolutionCustom,
      };

  String _shape(AppLocalizations l10n, VideoAspectRatio value) =>
      switch (value) {
        VideoAspectRatio.original => l10n.shapeOriginal,
        VideoAspectRatio.r16x9 => isolateLtr('16:9'),
        VideoAspectRatio.r9x16 => isolateLtr('9:16'),
        VideoAspectRatio.r1x1 => isolateLtr('1:1'),
        VideoAspectRatio.r4x5 => isolateLtr('4:5'),
      };

  String _frameRate(AppLocalizations l10n, VideoFrameRate value) =>
      switch (value) {
        VideoFrameRate.original => l10n.frameRateOriginal,
        VideoFrameRate.fps60 => isolateLtr('60'),
        VideoFrameRate.fps30 => isolateLtr('30'),
        VideoFrameRate.fps24 => isolateLtr('24'),
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final VideoOptions options = settings.options;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.videoOptionsTitle,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(color: context.colors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.sm),
        ChoiceRow<VideoResolution>(
          label: l10n.videoResolutionLabel,
          values: VideoResolution.values,
          selected: options.resolution,
          labelFor: (VideoResolution value) => _resolution(l10n, value),
          onChanged: (VideoResolution value) =>
              _apply(options.copyWith(resolution: value)),
        ),
        ChoiceRow<VideoAspectRatio>(
          label: l10n.videoShapeLabel,
          values: VideoAspectRatio.values,
          selected: options.aspectRatio,
          labelFor: (VideoAspectRatio value) => _shape(l10n, value),
          onChanged: (VideoAspectRatio value) =>
              _apply(options.copyWith(aspectRatio: value)),
        ),
        if (options.aspectRatio != VideoAspectRatio.original)
          ChoiceRow<AspectMode>(
            label: l10n.videoFitLabel,
            values: AspectMode.values,
            selected: options.aspectMode,
            labelFor: (AspectMode value) =>
                value == AspectMode.crop ? l10n.videoFitCrop : l10n.videoFitPad,
            onChanged: (AspectMode value) =>
                _apply(options.copyWith(aspectMode: value)),
          ),
        ChoiceRow<VideoFrameRate>(
          label: l10n.videoFrameRateLabel,
          values: VideoFrameRate.values,
          selected: options.frameRate,
          labelFor: (VideoFrameRate value) => _frameRate(l10n, value),
          onChanged: (VideoFrameRate value) =>
              _apply(options.copyWith(frameRate: value)),
        ),
        ChoiceRow<VideoCodec>(
          label: l10n.videoCodecLabel,
          values: VideoCodec.values,
          selected: options.codec,
          labelFor: (VideoCodec value) =>
              isolateLtr(value == VideoCodec.h264 ? 'H.264' : 'H.265'),
          onChanged: (VideoCodec value) =>
              _apply(options.copyWith(codec: value)),
        ),
        ChoiceRow<AudioOption>(
          label: l10n.videoAudioLabel,
          values: AudioOption.values,
          selected: options.audio,
          labelFor: (AudioOption value) => switch (value) {
            AudioOption.keep => l10n.audioKeep,
            AudioOption.reduce => l10n.audioReduce,
            AudioOption.remove => l10n.audioRemove,
          },
          onChanged: (AudioOption value) =>
              _apply(options.copyWith(audio: value)),
        ),
      ],
    );
  }
}
