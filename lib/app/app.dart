import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme/app_theme.dart';
import '../features/settings/domain/entities/app_language.dart';
import '../features/settings/domain/entities/app_theme_mode.dart';
import '../features/history/presentation/logic/history_cubit.dart';
import '../features/image_compress/domain/services/image_compressor.dart';
import '../features/image_resize/domain/services/image_resizer.dart';
import '../features/media_pick/domain/services/media_picker.dart';
import '../features/media_pick/presentation/logic/pick_image_cubit.dart';
import '../features/result/domain/services/result_exporter.dart';
import '../features/video_compress/domain/services/video_compressor.dart';
import '../features/video_compress/domain/services/video_probe.dart';
import '../features/settings/presentation/logic/language_cubit.dart';
import '../features/settings/presentation/logic/preferences_cubit.dart';
import '../features/settings/presentation/logic/theme_cubit.dart';
import '../l10n/generated/app_localizations.dart';
import 'hillclimb_debug_extensions.dart';
import 'routes.dart';

/// The app widget: two themes, two languages, one route table.
class QuvloxCompressorApp extends StatelessWidget {
  const QuvloxCompressorApp({
    super.key,
    required this.themeCubit,
    required this.languageCubit,
    required this.preferencesCubit,
    required this.pickImageCubit,
    required this.imageCompressor,
    required this.imageResizer,
    required this.resultExporter,
    required this.historyCubit,
    required this.mediaPicker,
    required this.videoProbe,
    required this.videoCompressor,
  });

  final ThemeCubit themeCubit;
  final LanguageCubit languageCubit;
  final PreferencesCubit preferencesCubit;
  final PickImageCubit pickImageCubit;
  final ImageCompressor imageCompressor;
  final ImageResizer imageResizer;
  final ResultExporter resultExporter;
  final HistoryCubit historyCubit;
  final MediaPicker mediaPicker;
  final VideoProbe videoProbe;
  final VideoCompressor videoCompressor;

  static final GlobalKey<NavigatorState> _navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    registerHillclimbDebugExtensions(
      onThemeMode: (String mode) => themeCubit.use(
        mode == 'dark' ? AppThemeMode.dark : AppThemeMode.light,
      ),
      onLocale: (String code) => languageCubit.use(AppLanguage.fromCode(code)),
      onNavigate: (String route, String? tab) {
        final NavigatorState? nav = _navigatorKey.currentState;
        if (nav == null) return;
        nav.pushNamedAndRemoveUntil(
          route,
          (Route<dynamic> r) => r.isFirst && route != AppRoutes.home,
        );
      },
      onResetView: (String route, String? tab) {
        final NavigatorState? nav = _navigatorKey.currentState;
        if (nav == null) return;
        nav.popUntil(
          (Route<dynamic> r) => r.settings.name == route || r.isFirst,
        );
      },
    );
    return MultiRepositoryProvider(
      providers: <RepositoryProvider<dynamic>>[
        RepositoryProvider<ImageCompressor>.value(value: imageCompressor),
        RepositoryProvider<ImageResizer>.value(value: imageResizer),
        RepositoryProvider<ResultExporter>.value(value: resultExporter),
        RepositoryProvider<MediaPicker>.value(value: mediaPicker),
        RepositoryProvider<VideoProbe>.value(value: videoProbe),
        RepositoryProvider<VideoCompressor>.value(value: videoCompressor),
      ],
      child: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<ThemeCubit>.value(value: themeCubit),
          BlocProvider<LanguageCubit>.value(value: languageCubit),
          BlocProvider<PreferencesCubit>.value(value: preferencesCubit),
          BlocProvider<PickImageCubit>.value(value: pickImageCubit),
          BlocProvider<HistoryCubit>.value(value: historyCubit),
        ],
        child: BlocBuilder<ThemeCubit, AppThemeMode>(
          builder: (BuildContext context, AppThemeMode mode) {
            return BlocBuilder<LanguageCubit, AppLanguage>(
              builder: (BuildContext context, AppLanguage language) {
                return MaterialApp(
                  navigatorKey: _navigatorKey,
                  debugShowCheckedModeBanner: false,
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
                  initialRoute: AppRoutes.splash,
                  onGenerateInitialRoutes: (_) => <Route<dynamic>>[
                    AppRoutes.onGenerateRoute(
                      const RouteSettings(name: AppRoutes.splash),
                    ),
                  ],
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
