import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/video_compression_settings.dart';
import '../../domain/entities/video_info.dart';
import '../../domain/entities/video_preset.dart';
import '../logic/video_compress_cubit.dart';
import 'preset_row.dart';
import 'video_info_line.dart';

/// What the video is, the four presets, the audio switch, and the button.
class VideoControls extends StatelessWidget {
  const VideoControls({super.key, required this.info, required this.settings});

  final VideoInfo info;
  final VideoCompressionSettings settings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final VideoCompressCubit cubit = context.read<VideoCompressCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        VideoInfoLine(info: info),
        PresetRow(
          info: info,
          preset: settings.preset,
          onChanged: (VideoPreset preset) => cubit.updateSettings(
            settings.copyWith(preset: preset, clearCustom: true),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: settings.removeAudio,
          onChanged: (bool value) =>
              cubit.updateSettings(settings.copyWith(removeAudio: value)),
          title: Text(
            l10n.removeAudioLabel,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.colors.textPrimary),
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
