import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/video_compression_settings.dart';
import '../../domain/entities/video_info.dart';
import '../../domain/entities/video_source.dart';
import '../../domain/entities/video_options.dart';
import '../../domain/entities/video_preset.dart';
import '../logic/video_compress_cubit.dart';
import 'preset_row.dart';
import 'video_options_panel.dart';
import 'video_info_line.dart';

/// What the video is, the four presets, the audio switch, and the button.
class VideoControls extends StatelessWidget {
  const VideoControls({
    super.key,
    required this.info,
    required this.settings,
    required this.source,
    this.interrupted = false,
  });

  final VideoInfo info;
  final VideoSource source;

  /// True when the last run was stopped by the app losing the foreground.
  final bool interrupted;
  final VideoCompressionSettings settings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final VideoCompressCubit cubit = context.read<VideoCompressCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        VideoInfoLine(info: info, source: source),
        if (interrupted)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
            child: Text(
              l10n.videoInterrupted,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: context.colors.warning),
            ),
          ),
        PresetRow(
          info: info,
          preset: settings.preset,
          onChanged: (VideoPreset preset) => cubit.updateSettings(
            settings.copyWith(preset: preset, clearCustom: true),
          ),
        ),
        VideoOptionsPanel(
          settings: settings,
          onChanged: (VideoCompressionSettings next) => cubit.updateSettings(
            next.copyWith(
              removeAudio: next.options.audio == AudioOption.remove,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: cubit.run,
            child: Text(l10n.videoCompressAction),
          ),
        ),
      ],
    );
  }
}
