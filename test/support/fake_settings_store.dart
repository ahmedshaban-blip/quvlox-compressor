import 'package:quvlox_compressor/core/preferences/default_compression_preferences.dart';
import 'package:quvlox_compressor/core/preferences/filename_suffix_sanitizer.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_theme_mode.dart';
import 'package:quvlox_compressor/features/settings/domain/repositories/settings_store.dart';

/// A settings store that keeps all preferences in memory for tests.
class FakeSettingsStore implements SettingsStore {
  FakeSettingsStore({
    this.language = AppLanguage.arabic,
    this.mode = AppThemeMode.light,
    this.defaults = const CompressionDefaults(),
  });

  AppLanguage language;
  AppThemeMode mode;
  CompressionDefaults defaults;

  @override
  AppLanguage readLanguage() => language;

  @override
  Future<void> writeLanguage(AppLanguage value) async => language = value;

  @override
  AppThemeMode readTheme() => mode;

  @override
  Future<void> writeTheme(AppThemeMode value) async => mode = value;

  @override
  CompressionDefaults readCompressionDefaults() => defaults;

  @override
  Future<void> writeImageDefaults(DefaultImagePreferences image) async =>
      defaults = defaults.copyWith(image: image);

  @override
  Future<void> writeVideoDefaults(DefaultVideoPreferences video) async =>
      defaults = defaults.copyWith(video: video);

  @override
  Future<void> writeBatchDefaults(DefaultBatchPreferences batch) async =>
      defaults = defaults.copyWith(batch: batch);

  @override
  Future<void> writeFilenameSuffix(String suffix) async =>
      defaults = defaults.copyWith(
        filenameSuffix: FilenameSuffixSanitizer.sanitizeOrDefault(suffix),
      );

  @override
  Future<void> resetAll() async {
    language = AppLanguage.arabic;
    mode = AppThemeMode.light;
    defaults = const CompressionDefaults();
  }
}
