import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_theme_mode.dart';
import 'package:quvlox_compressor/features/settings/domain/repositories/settings_store.dart';

/// A settings store that keeps its two values in memory.
class FakeSettingsStore implements SettingsStore {
  FakeSettingsStore({
    this.language = AppLanguage.arabic,
    this.mode = AppThemeMode.light,
  });

  AppLanguage language;
  AppThemeMode mode;

  @override
  AppLanguage readLanguage() => language;

  @override
  Future<void> writeLanguage(AppLanguage value) async => language = value;

  @override
  AppThemeMode readTheme() => mode;

  @override
  Future<void> writeTheme(AppThemeMode value) async => mode = value;
}
