import 'package:material_ui/material_ui.dart';

import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/social_resize_preset.dart';
import 'resize_labels.dart';

/// Platform tabs and equal-width preset pills for each supported size group.
class SocialPresetSelector extends StatelessWidget {
  const SocialPresetSelector({
    super.key,
    required this.platform,
    required this.selectedPreset,
    required this.onPlatformChanged,
    required this.onPresetSelected,
  });

  final SocialResizePlatform platform;
  final SocialResizePreset? selectedPreset;
  final ValueChanged<SocialResizePlatform> onPlatformChanged;
  final ValueChanged<SocialResizePreset> onPresetSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<SocialResizePreset> presets = SocialResizePreset.forPlatform(
      platform,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              for (final SocialResizePlatform item
                  in SocialResizePlatform.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
                  child: ChoiceChip(
                    label: Text(resizePlatformLabel(l10n, item)),
                    selected: platform == item,
                    onSelected: (_) => onPlatformChanged(item),
                  ),
                ),
            ],
          ),
        ),
        if (presets.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              for (final SocialResizePreset preset in presets)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: AppSpacing.xxs,
                    ),
                    child: _PresetPill(
                      preset: preset,
                      selected: selectedPreset == preset,
                      onSelected: () => onPresetSelected(preset),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _PresetPill extends StatelessWidget {
  const _PresetPill({
    required this.preset,
    required this.selected,
    required this.onSelected,
  });

  final SocialResizePreset preset;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onSelected(),
      label: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              resizePresetLabel(l10n, preset.label),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              isolateLtr('${preset.width} × ${preset.height}'),
              maxLines: 1,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}
