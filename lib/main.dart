import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/di/injector.dart';
import 'features/settings/presentation/logic/language_cubit.dart';
import 'features/settings/presentation/logic/theme_cubit.dart';

/// Bootstrap only: dependencies, then the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(
    QuvloxCompressorApp(
      themeCubit: getIt<ThemeCubit>(),
      languageCubit: getIt<LanguageCubit>(),
    ),
  );
}
