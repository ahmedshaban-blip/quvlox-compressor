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
        SegmentedButton<ImageFormat>(
          segments: <ButtonSegment<ImageFormat>>[
            ButtonSegment<ImageFormat>(
              value: ImageFormat.jpeg,
              label: Text('JPEG'),
            ),
            ButtonSegment<ImageFormat>(
              value: ImageFormat.png,
              label: Text('PNG'),
            ),
            ButtonSegment<ImageFormat>(
              value: ImageFormat.webp,
              label: Text('WebP'),
            ),
            ButtonSegment<ImageFormat>(
              value: ImageFormat.sameAsOriginal,
              label: Text(l10n.formatSameAsOriginal),
            ),
          ],
          selected: <ImageFormat>{format},
          onSelectionChanged: (Set<ImageFormat> selection) =>
              onChanged(selection.first),
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}
