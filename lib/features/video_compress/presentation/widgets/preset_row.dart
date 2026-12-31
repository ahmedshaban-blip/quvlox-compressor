import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/video_info.dart';
import '../../domain/entities/video_preset.dart';

/// The four presets, each with what it should weigh.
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

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int estimate = preset.estimatedBytes(info);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.xs,
          children: <Widget>[
            for (final VideoPreset value in VideoPreset.values)
              ChoiceChip(
                label: Text(_label(l10n, value)),
                selected: preset == value,
                onSelected: (_) => onChanged(value),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.videoEstimate(formatByteSize(estimate)),
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
