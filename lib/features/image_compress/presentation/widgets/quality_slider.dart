import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Quality, 1 to 100, with the number next to the label so the choice is
/// visible rather than implied by a handle position.
class QualitySlider extends StatelessWidget {
  const QualitySlider({
    super.key,
    required this.quality,
    required this.onChanged,
  });

  final int quality;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '${l10n.qualityLabel} · $quality',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.colors.textSecondary),
        ),
        Slider(
          value: quality.toDouble(),
          min: 1,
          max: 100,
          divisions: 99,
          label: '$quality',
          onChanged: (double value) => onChanged(value.round()),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}
