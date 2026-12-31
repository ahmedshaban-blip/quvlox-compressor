import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/settings/data/shared_preferences_settings_store.dart';
import '../../features/settings/domain/repositories/settings_store.dart';
import '../../features/settings/presentation/logic/language_cubit.dart';
import '../../features/settings/presentation/logic/theme_cubit.dart';

/// The one place a dependency is registered.
///
/// The store is a singleton because it wraps one platform object; the two
/// settings cubits are singletons because the app-wide providers hand the same
/// instance down, and their state is the app's state.
final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<SettingsStore>(
    () => SharedPreferencesSettingsStore(prefs),
  );
  getIt.registerLazySingleton<ThemeCubit>(
    () => ThemeCubit(getIt<SettingsStore>()),
  );
  getIt.registerLazySingleton<LanguageCubit>(
    () => LanguageCubit(getIt<SettingsStore>()),
  );
}
