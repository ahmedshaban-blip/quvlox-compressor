import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// The largest side of the result: the original, or one of three caps.
class SizeChoiceRow extends StatelessWidget {
  const SizeChoiceRow({
    super.key,
    required this.maxDimension,
    required this.onChanged,
  });

  final int? maxDimension;
  final ValueChanged<int?> onChanged;

  static const List<int?> _choices = <int?>[null, 2048, 1280, 720];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.maxSizeLabel,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          children: <Widget>[
            for (final int? choice in _choices)
              ChoiceChip(
                label: Text(choice == null ? l10n.sizeOriginal : '$choice px'),
                selected: maxDimension == choice,
                onSelected: (_) => onChanged(choice),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}
