import 'package:material_ui/material_ui.dart';

import '../../../../core/preferences/default_compression_preferences.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'settings_section_card.dart';

/// Default video compression preferences applied to new sessions.
class VideoDefaultsSection extends StatelessWidget {
  const VideoDefaultsSection({
    super.key,
    required this.defaults,
    required this.onChanged,
  });

  final DefaultVideoPreferences defaults;
  final ValueChanged<DefaultVideoPreferences> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final TextStyle labelStyle = AppTypography.body.copyWith(
      color: colors.textPrimary,
    );
    return SettingsSectionCard(
      title: l10n.settingsSectionVideoDefaults,
      icon: Icons.videocam_outlined,
      children: <Widget>[
        Text(l10n.settingsVideoPresetDefault, style: labelStyle),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final String preset in DefaultVideoPreferences.allowedPresets)
              ChoiceChip(
                label: Text(_presetLabel(l10n, preset)),
                selected: defaults.presetName == preset,
                onSelected: (_) =>
                    onChanged(defaults.copyWith(presetName: preset)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.settingsVideoCodecDefault, style: labelStyle),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          children: <Widget>[
            for (final String codec in DefaultVideoPreferences.allowedCodecs)
              ChoiceChip(
                label: Text(codec == 'h265' ? 'H.265' : 'H.264'),
                selected: defaults.codecName == codec,
                onSelected: (_) =>
                    onChanged(defaults.copyWith(codecName: codec)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          l10n.settingsVideoCodecH265Note,
          style: AppTypography.label.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.settingsVideoAudioDefault, style: labelStyle),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final String audio
                in DefaultVideoPreferences.allowedAudioOptions)
              ChoiceChip(
                label: Text(_audioLabel(l10n, audio)),
                selected: defaults.audioOptionName == audio,
                onSelected: (_) =>
                    onChanged(defaults.copyWith(audioOptionName: audio)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.settingsVideoFrameRateDefault, style: labelStyle),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final String fps in DefaultVideoPreferences.allowedFrameRates)
              ChoiceChip(
                label: Text(_fpsLabel(l10n, fps)),
                selected: defaults.frameRateName == fps,
                onSelected: (_) =>
                    onChanged(defaults.copyWith(frameRateName: fps)),
              ),
          ],
        ),
      ],
    );
  }

  String _presetLabel(AppLocalizations l10n, String preset) => switch (preset) {
    'original' => l10n.presetOriginal,
    'high' => l10n.presetHigh,
    'medium' => l10n.presetMedium,
    _ => l10n.presetLow,
  };

  String _audioLabel(AppLocalizations l10n, String audio) => switch (audio) {
    'reduce' => l10n.audioReduce,
    'remove' => l10n.audioRemove,
    _ => l10n.audioKeep,
  };

  String _fpsLabel(AppLocalizations l10n, String fps) => switch (fps) {
    'fps60' => '60',
    'fps30' => '30',
    'fps24' => '24',
    _ => l10n.frameRateOriginal,
  };
}
