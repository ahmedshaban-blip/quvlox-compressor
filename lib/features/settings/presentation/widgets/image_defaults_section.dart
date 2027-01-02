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
    final TextStyle sublabelStyle = AppTypography.label.copyWith(
      color: colors.textSecondary,
      fontWeight: FontWeight.w600,
    );
    final List<String> formats = DefaultImagePreferences.allowedFormats;
    final ChipThemeData cohesiveChipTheme = ChipTheme.of(context).copyWith(
      selectedColor: colors.primary,
      checkmarkColor: colors.onPrimary,
      secondaryLabelStyle: AppTypography.label.copyWith(
        color: colors.onPrimary,
      ),
    );
    return SettingsSectionCard(
      compact: true,
      title: l10n.settingsSectionImageDefaults,
      subtitle: l10n.settingsDefaultsNote,
      icon: Icons.image_outlined,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(l10n.settingsImageQualityDefault, style: sublabelStyle),
            Text(
              '${defaults.quality}%',
              style: AppTypography.numeric.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: colors.primary,
            inactiveTrackColor: colors.textSecondary.withValues(alpha: 0.34),
            thumbColor: colors.primary,
            overlayColor: colors.primary.withValues(alpha: 0.14),
            padding: EdgeInsets.zero,
          ),
          child: Slider(
            value: defaults.quality.toDouble(),
            min: 1,
            max: 100,
            divisions: 99,
            label: '${defaults.quality}%',
            onChanged: (double value) =>
                onChanged(defaults.copyWith(quality: value.round())),
          ),
        ),
        if (isPng) ...<Widget>[
          Text(
            l10n.settingsImagePngQualityNote,
            style: AppTypography.label.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.settingsImageFormatDefault, style: sublabelStyle),
        const SizedBox(height: AppSpacing.xxs),
        ChipTheme(
          data: cohesiveChipTheme,
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  for (int i = 0; i < 2 && i < formats.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: _FormatOptionChip(
                        label: _formatLabel(l10n, formats[i]),
                        selected: defaults.formatName == formats[i],
                        onSelected: () => onChanged(
                          defaults.copyWith(formatName: formats[i]),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              Row(
                children: <Widget>[
                  for (int i = 2; i < 4 && i < formats.length; i++) ...<Widget>[
                    if (i > 2) const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: _FormatOptionChip(
                        label: _formatLabel(l10n, formats[i]),
                        selected: defaults.formatName == formats[i],
                        onSelected: () => onChanged(
                          defaults.copyWith(formatName: formats[i]),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.settingsImageMaxDimensionDefault, style: sublabelStyle),
        const SizedBox(height: AppSpacing.xxs),
        ChipTheme(
          data: cohesiveChipTheme,
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: <Widget>[
              ChoiceChip(
                label: Text(l10n.sizeOriginal),
                selected: defaults.maxDimension == null,
                onSelected: (_) =>
                    onChanged(defaults.copyWith(clearMaxDimension: true)),
              ),
              for (final int dim
                  in DefaultImagePreferences.allowedMaxDimensions)
                ChoiceChip(
                  label: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(l10n.settingsDimensionCap(dim)),
                  ),
                  selected: defaults.maxDimension == dim,
                  onSelected: (_) =>
                      onChanged(defaults.copyWith(maxDimension: dim)),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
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

class _FormatOptionChip extends StatelessWidget {
  const _FormatOptionChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ChoiceChip(
      label: SizedBox(
        width: double.infinity,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (selected) ...<Widget>[
              Icon(Icons.check_rounded, size: 16, color: colors.onPrimary),
              const SizedBox(width: AppSpacing.xxs),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
    );
  }
}
