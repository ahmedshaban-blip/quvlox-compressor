import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme_context.dart';
import '../../l10n/generated/app_localizations.dart';
import '../routes.dart';

/// Opens the settings screen, where the theme and the language live.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AppLocalizations.of(context).navSettings,
      color: context.colors.textSecondary,
      visualDensity: VisualDensity.compact,
      iconSize: 20,
      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.settings),
      icon: const Icon(Icons.settings_outlined),
    );
  }
}
