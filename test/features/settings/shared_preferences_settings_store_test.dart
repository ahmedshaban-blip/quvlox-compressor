import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/settings/data/shared_preferences_settings_store.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_theme_mode.dart';
import 'package:quvlox_compressor/features/settings/presentation/logic/language_cubit.dart';
import 'package:quvlox_compressor/features/settings/presentation/logic/theme_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The real store, against the platform key-value plugin's test double: this
/// is what proves a choice survives a restart, not the in-memory fake.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a fresh install starts on Arabic and the light theme', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferencesSettingsStore store = SharedPreferencesSettingsStore(
      await SharedPreferences.getInstance(),
    );

    expect(store.readLanguage(), AppLanguage.arabic);
    expect(store.readTheme(), AppThemeMode.light);
  });

  test(
    'a written choice is read back by a new store, as a restart would',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferencesSettingsStore first =
          SharedPreferencesSettingsStore(await SharedPreferences.getInstance());

      LanguageCubit(first).use(AppLanguage.english);
      ThemeCubit(first).use(AppThemeMode.dark);

      await Future<void>.delayed(Duration.zero);
      final SharedPreferencesSettingsStore afterRestart =
          SharedPreferencesSettingsStore(await SharedPreferences.getInstance());
      expect(LanguageCubit(afterRestart).state, AppLanguage.english);
      expect(ThemeCubit(afterRestart).state, AppThemeMode.dark);
    },
  );
}
