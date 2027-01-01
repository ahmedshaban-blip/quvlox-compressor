import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/image_format.dart';

/// JPEG or PNG.
class FormatChoiceRow extends StatelessWidget {
  const FormatChoiceRow({
    super.key,
    required this.format,
    required this.onChanged,
  });

  final ImageFormat format;
  final ValueChanged<ImageFormat> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.formatLabel,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            // Chips rather than a segmented button: four formats do not fit a
            // phone's width in one row, and a wrapped label is worse than a
            // chip that moves to the next line.
            for (final (ImageFormat value, String label)
                in <(ImageFormat, String)>[
                  (ImageFormat.jpeg, 'JPEG'),
                  (ImageFormat.png, 'PNG'),
                  (ImageFormat.webp, 'WebP'),
                  (ImageFormat.sameAsOriginal, l10n.formatSameAsOriginal),
                ])
              ChoiceChip(
                label: Text(label),
                selected: format == value,
                onSelected: (bool _) => onChanged(value),
              ),
          ],
        ),
      ],
    );
  }
}
