import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme/app_theme.dart';
import '../features/settings/domain/entities/app_language.dart';
import '../features/settings/domain/entities/app_theme_mode.dart';
import '../features/image_compress/domain/services/image_compressor.dart';
import '../features/media_pick/presentation/logic/pick_image_cubit.dart';
import '../features/settings/presentation/logic/language_cubit.dart';
import '../features/settings/presentation/logic/theme_cubit.dart';
import '../l10n/generated/app_localizations.dart';
import 'routes.dart';

/// The app widget: two themes, two languages, one route table.
class QuvloxCompressorApp extends StatelessWidget {
  const QuvloxCompressorApp({
    super.key,
    required this.themeCubit,
    required this.languageCubit,
    required this.pickImageCubit,
    required this.imageCompressor,
  });

  final ThemeCubit themeCubit;
  final LanguageCubit languageCubit;
  final PickImageCubit pickImageCubit;
  final ImageCompressor imageCompressor;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<ImageCompressor>.value(
      value: imageCompressor,
      child: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<ThemeCubit>.value(value: themeCubit),
          BlocProvider<LanguageCubit>.value(value: languageCubit),
          BlocProvider<PickImageCubit>.value(value: pickImageCubit),
        ],
        child: BlocBuilder<ThemeCubit, AppThemeMode>(
          builder: (BuildContext context, AppThemeMode mode) {
            return BlocBuilder<LanguageCubit, AppLanguage>(
              builder: (BuildContext context, AppLanguage language) {
                return MaterialApp(
                  onGenerateTitle: (BuildContext context) =>
                      AppLocalizations.of(context).appTitle,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  locale: Locale(language.code),
                  theme: AppTheme.light(),
                  darkTheme: AppTheme.dark(),
                  themeMode: mode == AppThemeMode.dark
                      ? ThemeMode.dark
                      : ThemeMode.light,
                  onGenerateRoute: AppRoutes.onGenerateRoute,
                );
              },
            );
          },
        ),
      ),
    );
  }
}
