import '../../../../core/preferences/default_compression_preferences.dart';
import '../entities/app_language.dart';
import '../entities/app_theme_mode.dart';

/// What the app remembers between launches.
///
/// A contract, so the Cubits are tested against a fake and the real store is
/// the only thing that touches the platform.
abstract interface class SettingsStore implements CompressionDefaultsProvider {
  AppLanguage readLanguage();
  Future<void> writeLanguage(AppLanguage language);
  AppThemeMode readTheme();
  Future<void> writeTheme(AppThemeMode mode);

  @override
  CompressionDefaults readCompressionDefaults();
  Future<void> writeImageDefaults(DefaultImagePreferences image);
  Future<void> writeVideoDefaults(DefaultVideoPreferences video);
  Future<void> writeBatchDefaults(DefaultBatchPreferences batch);
  Future<void> writeFilenameSuffix(String suffix);
  Future<void> resetAll();
}
