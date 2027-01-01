import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/video_info.dart';
import '../../domain/entities/video_preset.dart';
import 'video_option_tile.dart';
import 'video_section_card.dart';

/// Four equal-width quality presets inside a distinct card with a dynamic
/// one-line cue explaining the selected preset.
class PresetRow extends StatelessWidget {
  const PresetRow({
    super.key,
    required this.info,
    required this.preset,
    required this.onChanged,
  });

  final VideoInfo info;
  final VideoPreset preset;
  final ValueChanged<VideoPreset> onChanged;

  String _label(AppLocalizations l10n, VideoPreset value) => switch (value) {
    VideoPreset.original => l10n.presetOriginal,
    VideoPreset.high => l10n.presetHigh,
    VideoPreset.medium => l10n.presetMedium,
    VideoPreset.low => l10n.presetLow,
  };

  String _hint(AppLocalizations l10n, VideoPreset value) => switch (value) {
    VideoPreset.original => l10n.videoPresetHintOriginal,
    VideoPreset.high => l10n.videoPresetHintHigh,
    VideoPreset.medium => l10n.videoPresetHintMedium,
    VideoPreset.low => l10n.videoPresetHintLow,
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return VideoSectionCard(
      title: l10n.videoPresetsTitle,
      subtitle: _hint(l10n, preset),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < VideoPreset.values.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: VideoOptionTile(
                label: _label(l10n, VideoPreset.values[i]),
                selected: preset == VideoPreset.values[i],
                isPrimary: true,
                onTap: () => onChanged(VideoPreset.values[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
