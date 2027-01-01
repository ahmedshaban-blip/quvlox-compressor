import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme_context.dart';
import '../../l10n/generated/app_localizations.dart';
import '../routes.dart';

/// Opens the history of past compressions.
class HistoryButton extends StatelessWidget {
  const HistoryButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AppLocalizations.of(context).historyTitle,
      color: context.colors.textSecondary,
      visualDensity: VisualDensity.compact,
      iconSize: 20,
      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.history),
      icon: const Icon(Icons.history_rounded),
    );
  }
}
