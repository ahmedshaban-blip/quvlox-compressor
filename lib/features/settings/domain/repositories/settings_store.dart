import '../entities/app_language.dart';
import '../entities/app_theme_mode.dart';

/// What the app remembers between launches.
///
/// A contract, so the Cubits are tested against a fake and the real store is
/// the only thing that touches the platform.
abstract interface class SettingsStore {
  AppLanguage readLanguage();
  Future<void> writeLanguage(AppLanguage language);
  AppThemeMode readTheme();
  Future<void> writeTheme(AppThemeMode mode);
}
