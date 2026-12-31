import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/theme_context.dart';
import '../../features/settings/presentation/logic/theme_cubit.dart';
import '../../l10n/generated/app_localizations.dart';
import 'home_body.dart';
import 'settings_button.dart';
import 'theme_toggle_button.dart';

/// The app frame: the app bar, the theme switch, and the current body.
class AppShellScreen extends StatelessWidget {
  const AppShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocProvider<ThemeCubit>.value(
      value: context.read<ThemeCubit>(),
      child: Scaffold(
        backgroundColor: context.colors.background,
        appBar: AppBar(
          backgroundColor: context.colors.background,
          surfaceTintColor: context.colors.background,
          title: Text(
            l10n.appTitle,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: context.colors.textPrimary),
          ),
          actions: const <Widget>[ThemeToggleButton(), SettingsButton()],
        ),
        body: const HomeBody(),
      ),
    );
  }
}
