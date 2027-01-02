import 'package:material_ui/material_ui.dart';

import '../../../../core/preferences/default_compression_preferences.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'settings_section_card.dart';

/// Default image compression preferences applied to new sessions.
class ImageDefaultsSection extends StatelessWidget {
  const ImageDefaultsSection({
    super.key,
    required this.defaults,
    required this.onChanged,
  });

  final DefaultImagePreferences defaults;
  final ValueChanged<DefaultImagePreferences> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final bool isPng = defaults.formatName == 'png';
    return SettingsSectionCard(
      title: l10n.settingsSectionImageDefaults,
      subtitle: l10n.settingsDefaultsNote,
      icon: Icons.image_outlined,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              l10n.settingsImageQualityDefault,
              style: AppTypography.body.copyWith(color: colors.textPrimary),
            ),
            Text(
              '${defaults.quality}%',
              style: AppTypography.numericSmall.copyWith(color: colors.accent),
            ),
          ],
        ),
        Slider(
          value: defaults.quality.toDouble(),
          min: 1,
          max: 100,
          divisions: 99,
          label: '${defaults.quality}%',
          onChanged: (double value) =>
              onChanged(defaults.copyWith(quality: value.round())),
        ),
        if (isPng) ...<Widget>[
          Text(
            l10n.settingsImagePngQualityNote,
            style: AppTypography.label.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Text(
          l10n.settingsImageFormatDefault,
          style: AppTypography.body.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final String format in DefaultImagePreferences.allowedFormats)
              ChoiceChip(
                label: Text(_formatLabel(l10n, format)),
                selected: defaults.formatName == format,
                onSelected: (_) =>
                    onChanged(defaults.copyWith(formatName: format)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.settingsImageMaxDimensionDefault,
          style: AppTypography.body.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            ChoiceChip(
              label: Text(l10n.sizeOriginal),
              selected: defaults.maxDimension == null,
              onSelected: (_) =>
                  onChanged(defaults.copyWith(clearMaxDimension: true)),
            ),
            for (final int dim in DefaultImagePreferences.allowedMaxDimensions)
              ChoiceChip(
                label: Text(l10n.settingsDimensionCap(dim)),
                selected: defaults.maxDimension == dim,
                onSelected: (_) =>
                    onChanged(defaults.copyWith(maxDimension: dim)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SwitchListTile(
          contentPadding: EdgeInsetsDirectional.zero,
          title: Text(l10n.keepMetadataLabel),
          subtitle: Text(l10n.keepMetadataHint),
          value: defaults.keepMetadata,
          onChanged: (bool value) =>
              onChanged(defaults.copyWith(keepMetadata: value)),
        ),
      ],
    );
  }

  String _formatLabel(AppLocalizations l10n, String format) => switch (format) {
    'jpeg' => 'JPEG',
    'png' => 'PNG',
    'webp' => 'WebP',
    _ => l10n.formatSameAsOriginal,
  };
}
