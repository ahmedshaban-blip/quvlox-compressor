import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme/app_theme.dart';
import '../features/settings/domain/entities/app_theme_mode.dart';
import '../features/settings/presentation/logic/theme_cubit.dart';
import '../l10n/generated/app_localizations.dart';
import 'routes.dart';

/// The app widget: two themes, two languages, one route table.
class QuvloxCompressorApp extends StatelessWidget {
  const QuvloxCompressorApp({super.key, required this.themeCubit});

  final ThemeCubit themeCubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ThemeCubit>.value(
      value: themeCubit,
      child: BlocBuilder<ThemeCubit, AppThemeMode>(
        builder: (BuildContext context, AppThemeMode mode) {
          return MaterialApp(
            onGenerateTitle: (BuildContext context) =>
                AppLocalizations.of(context).appTitle,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('ar'),
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: mode == AppThemeMode.dark
                ? ThemeMode.dark
                : ThemeMode.light,
            onGenerateRoute: AppRoutes.onGenerateRoute,
          );
        },
      ),
    );
  }
}
