import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// The engine is working: a bar that moves, and a line that says what is
/// happening, rather than a bare spinner.
class CompressingView extends StatelessWidget {
  const CompressingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          AppLocalizations.of(context).compressing,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        const LinearProgressIndicator(minHeight: 4),
      ],
    );
  }
}
