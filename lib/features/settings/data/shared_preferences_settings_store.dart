import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/app_language.dart';
import '../domain/entities/app_theme_mode.dart';
import '../domain/repositories/settings_store.dart';

/// Settings kept in the platform's own key-value store.
class SharedPreferencesSettingsStore implements SettingsStore {
  SharedPreferencesSettingsStore(this._prefs);

  final SharedPreferences _prefs;

  static const String _languageKey = 'settings.language';
  static const String _themeKey = 'settings.theme';

  @override
  AppLanguage readLanguage() =>
      AppLanguage.fromCode(_prefs.getString(_languageKey));

  @override
  Future<void> writeLanguage(AppLanguage language) =>
      _prefs.setString(_languageKey, language.code);

  @override
  AppThemeMode readTheme() {
    final String? stored = _prefs.getString(_themeKey);
    return AppThemeMode.values.firstWhere(
      (AppThemeMode mode) => mode.name == stored,
      orElse: () => AppThemeMode.light,
    );
  }

  @override
  Future<void> writeTheme(AppThemeMode mode) =>
      _prefs.setString(_themeKey, mode.name);
}
