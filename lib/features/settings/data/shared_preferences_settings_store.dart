import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/preferences/default_compression_preferences.dart';
import '../../../../core/preferences/filename_suffix_sanitizer.dart';
import '../domain/entities/app_language.dart';
import '../domain/entities/app_theme_mode.dart';
import '../domain/repositories/settings_store.dart';

/// Settings kept in the platform's own key-value store.
class SharedPreferencesSettingsStore implements SettingsStore {
  SharedPreferencesSettingsStore(this._prefs);

  final SharedPreferences _prefs;

  static const String _languageKey = 'settings.language';
  static const String _themeKey = 'settings.theme';

  static const String _imageQualityKey = 'settings.image.quality';
  static const String _imageFormatKey = 'settings.image.format';
  static const String _imageMaxDimKey = 'settings.image.maxDimension';
  static const String _imageKeepMetadataKey = 'settings.image.keepMetadata';

  static const String _videoPresetKey = 'settings.video.preset';
  static const String _videoCodecKey = 'settings.video.codec';
  static const String _videoAudioKey = 'settings.video.audio';
  static const String _videoFrameRateKey = 'settings.video.frameRate';

  static const String _batchContinueOnErrorKey =
      'settings.batch.continueOnError';
  static const String _batchApplyDefaultsKey =
      'settings.batch.applyDefaultImageSettings';
  static const String _batchCleanupTempKey =
      'settings.batch.cleanupTempFilesAfterSave';

  static const String _filenameSuffixKey = 'settings.output.filenameSuffix';

  static const List<String> _allKeys = <String>[
    _languageKey,
    _themeKey,
    _imageQualityKey,
    _imageFormatKey,
    _imageMaxDimKey,
    _imageKeepMetadataKey,
    _videoPresetKey,
    _videoCodecKey,
    _videoAudioKey,
    _videoFrameRateKey,
    _batchContinueOnErrorKey,
    _batchApplyDefaultsKey,
    _batchCleanupTempKey,
    _filenameSuffixKey,
  ];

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

  @override
  CompressionDefaults readCompressionDefaults() {
    return CompressionDefaults(
      image: _readImageDefaults(),
      video: _readVideoDefaults(),
      batch: _readBatchDefaults(),
      filenameSuffix: FilenameSuffixSanitizer.sanitizeOrDefault(
        _prefs.getString(_filenameSuffixKey),
      ),
    );
  }

  DefaultImagePreferences _readImageDefaults() {
    final int? rawQuality = _prefs.getInt(_imageQualityKey);
    final int quality = rawQuality == null ? 80 : rawQuality.clamp(1, 100);
    final String? rawFormat = _prefs.getString(_imageFormatKey);
    final String format =
        DefaultImagePreferences.allowedFormats.contains(rawFormat)
        ? rawFormat!
        : 'jpeg';
    final int? rawMaxDim = _prefs.getInt(_imageMaxDimKey);
    final int? maxDim =
        rawMaxDim != null &&
            DefaultImagePreferences.allowedMaxDimensions.contains(rawMaxDim)
        ? rawMaxDim
        : null;
    final bool keepMetadata = _prefs.getBool(_imageKeepMetadataKey) ?? false;
    return DefaultImagePreferences(
      quality: quality,
      formatName: format,
      maxDimension: maxDim,
      keepMetadata: keepMetadata,
    );
  }

  DefaultVideoPreferences _readVideoDefaults() {
    final String? rawPreset = _prefs.getString(_videoPresetKey);
    final String preset =
        DefaultVideoPreferences.allowedPresets.contains(rawPreset)
        ? rawPreset!
        : 'medium';
    final String? rawCodec = _prefs.getString(_videoCodecKey);
    final String codec =
        DefaultVideoPreferences.allowedCodecs.contains(rawCodec)
        ? rawCodec!
        : 'h264';
    final String? rawAudio = _prefs.getString(_videoAudioKey);
    final String audio =
        DefaultVideoPreferences.allowedAudioOptions.contains(rawAudio)
        ? rawAudio!
        : 'keep';
    final String? rawFps = _prefs.getString(_videoFrameRateKey);
    final String fps =
        DefaultVideoPreferences.allowedFrameRates.contains(rawFps)
        ? rawFps!
        : 'original';
    return DefaultVideoPreferences(
      presetName: preset,
      codecName: codec,
      audioOptionName: audio,
      frameRateName: fps,
    );
  }

  DefaultBatchPreferences _readBatchDefaults() {
    return DefaultBatchPreferences(
      continueOnError: _prefs.getBool(_batchContinueOnErrorKey) ?? true,
      applyDefaultImageSettings: _prefs.getBool(_batchApplyDefaultsKey) ?? true,
      cleanupTempFilesAfterSave: _prefs.getBool(_batchCleanupTempKey) ?? true,
    );
  }

  @override
  Future<void> writeImageDefaults(DefaultImagePreferences image) async {
    await _prefs.setInt(_imageQualityKey, image.quality.clamp(1, 100));
    await _prefs.setString(_imageFormatKey, image.formatName);
    if (image.maxDimension == null) {
      await _prefs.remove(_imageMaxDimKey);
    } else {
      await _prefs.setInt(_imageMaxDimKey, image.maxDimension!);
    }
    await _prefs.setBool(_imageKeepMetadataKey, image.keepMetadata);
  }

  @override
  Future<void> writeVideoDefaults(DefaultVideoPreferences video) async {
    await _prefs.setString(_videoPresetKey, video.presetName);
    await _prefs.setString(_videoCodecKey, video.codecName);
    await _prefs.setString(_videoAudioKey, video.audioOptionName);
    await _prefs.setString(_videoFrameRateKey, video.frameRateName);
  }

  @override
  Future<void> writeBatchDefaults(DefaultBatchPreferences batch) async {
    await _prefs.setBool(_batchContinueOnErrorKey, batch.continueOnError);
    await _prefs.setBool(
      _batchApplyDefaultsKey,
      batch.applyDefaultImageSettings,
    );
    await _prefs.setBool(_batchCleanupTempKey, batch.cleanupTempFilesAfterSave);
  }

  @override
  Future<void> writeFilenameSuffix(String suffix) {
    final String safe = FilenameSuffixSanitizer.sanitizeOrDefault(suffix);
    return _prefs.setString(_filenameSuffixKey, safe);
  }

  @override
  Future<void> resetAll() async {
    for (final String key in _allKeys) {
      await _prefs.remove(key);
    }
  }
}
