import 'package:material_ui/material_ui.dart';

import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'compress_section_card.dart';

/// Quality, 1 to 100, inside a clean card with a high-contrast value badge and
/// plain-language trade-off cues at either end of the track.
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
    final TextTheme textTheme = Theme.of(context).textTheme;
    return CompressSectionCard(
      title: l10n.qualityLabel,
      trailing: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(AppRadii.small),
          border: Border.all(color: context.colors.borderSubtle),
        ),
        child: Text(
          isolateLtr('$quality%'),
          style: textTheme.labelLarge?.copyWith(
            color: context.colors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      child: Column(
        children: <Widget>[
          SliderTheme(
            data: SliderTheme.of(context).copyWith(padding: EdgeInsets.zero),
            child: Slider(
              value: quality.toDouble(),
              min: 1,
              max: 100,
              divisions: 99,
              label: '$quality%',
              onChanged: (double value) => onChanged(value.round()),
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Row(
            children: <Widget>[
              Text(
                l10n.qualityLowHint,
                style: textTheme.bodySmall?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                l10n.qualityHighHint,
                style: textTheme.bodySmall?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
