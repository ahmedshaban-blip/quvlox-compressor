import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme_context.dart';
import '../../features/settings/domain/entities/app_theme_mode.dart';
import '../../features/settings/presentation/logic/theme_cubit.dart';
import '../../l10n/generated/app_localizations.dart';

/// Switches between the light and the dark theme.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppThemeMode mode = context.select((ThemeCubit cubit) => cubit.state);
    final bool isDark = mode == AppThemeMode.dark;
    return IconButton(
      tooltip: isDark ? l10n.themeLight : l10n.themeDark,
      color: context.colors.textSecondary,
      visualDensity: VisualDensity.compact,
      iconSize: 20,
      onPressed: () => context.read<ThemeCubit>().toggle(),
      icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
    );
  }
}
