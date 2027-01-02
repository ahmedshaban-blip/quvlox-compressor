import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/history/data/shared_preferences_history_repository.dart';
import '../../features/history/domain/repositories/history_repository.dart';
import '../../features/history/presentation/logic/history_cubit.dart';

import 'package:flutter/foundation.dart';

import '../../features/image_compress/data/dart_image_compressor.dart';
import '../../features/image_compress/data/flutter_image_compressor.dart';
import '../../features/image_compress/domain/services/image_compressor.dart';
import '../../features/image_resize/data/dart_image_resizer.dart';
import '../../features/image_resize/domain/services/image_resizer.dart';
import '../../features/image_resize/presentation/logic/image_resize_cubit.dart';
import '../../features/image_compress/presentation/logic/image_compress_cubit.dart';
import '../../features/media_pick/data/file_picker_media_picker.dart';
import '../../features/video_compress/data/method_channel_video_compressor.dart';
import '../../features/video_compress/data/method_channel_video_probe.dart';
import '../../features/video_compress/data/ffmpeg_video_engine.dart';
import '../../features/video_compress/data/missing_video_engine.dart';
import '../../features/video_compress/data/web_video_engine.dart';
import '../../features/video_compress/domain/services/video_compressor.dart';
import '../../features/video_compress/domain/services/video_probe.dart';
import '../../features/media_pick/domain/services/media_picker.dart';
import '../../features/media_pick/presentation/logic/pick_image_cubit.dart';
import '../../features/result/data/platform_result_exporter.dart';
import '../../features/result/domain/services/result_exporter.dart';
import '../../core/preferences/default_compression_preferences.dart';
import '../../features/settings/data/package_info_app_version_reader.dart';
import '../../features/settings/data/shared_preferences_settings_store.dart';
import '../../features/settings/data/temp_dir_cache_storage_service.dart';
import '../../features/settings/domain/repositories/settings_store.dart';
import '../../features/settings/domain/services/app_version_reader.dart';
import '../../features/settings/domain/services/cache_storage_service.dart';
import '../../features/settings/presentation/logic/app_version_cubit.dart';
import '../../features/settings/presentation/logic/language_cubit.dart';
import '../../features/settings/presentation/logic/preferences_cubit.dart';
import '../../features/settings/presentation/logic/storage_settings_cubit.dart';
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
  getIt.registerLazySingleton<CompressionDefaultsProvider>(
    () => getIt<SettingsStore>(),
  );
  getIt.registerLazySingleton<CacheStorageService>(
    TempDirCacheStorageService.new,
  );
  getIt.registerLazySingleton<AppVersionReader>(
    PackageInfoAppVersionReader.new,
  );
  getIt.registerLazySingleton<ThemeCubit>(
    () => ThemeCubit(getIt<SettingsStore>()),
  );
  getIt.registerLazySingleton<LanguageCubit>(
    () => LanguageCubit(getIt<SettingsStore>()),
  );
  getIt.registerLazySingleton<PreferencesCubit>(
    () => PreferencesCubit(getIt<SettingsStore>()),
  );
  getIt.registerFactory<StorageSettingsCubit>(
    () => StorageSettingsCubit(getIt<CacheStorageService>()),
  );
  getIt.registerFactory<AppVersionCubit>(
    () => AppVersionCubit(getIt<AppVersionReader>()),
  );
  getIt.registerLazySingleton<MediaPicker>(FilePickerMediaPicker.new);
  getIt.registerLazySingleton<ImageCompressor>(_selectImageCompressor);
  getIt.registerLazySingleton<ImageResizer>(DartImageResizer.new);
  getIt.registerLazySingleton<ResultExporter>(
    () => PlatformResultExporter(
      defaultsProvider: getIt<CompressionDefaultsProvider>(),
    ),
  );
  getIt.registerLazySingleton<VideoProbe>(_selectVideoProbe);
  getIt.registerLazySingleton<VideoCompressor>(_selectVideoCompressor);
  getIt.registerLazySingleton<HistoryRepository>(
    () => SharedPreferencesHistoryRepository(prefs),
  );
  getIt.registerLazySingleton<HistoryCubit>(
    () => HistoryCubit(getIt<HistoryRepository>()),
  );
  getIt.registerFactory<PickImageCubit>(
    () => PickImageCubit(getIt<MediaPicker>()),
  );
  getIt.registerFactory<ImageCompressCubit>(
    () => ImageCompressCubit(getIt<ImageCompressor>()),
  );
  getIt.registerFactory<ImageResizeCubit>(
    () => ImageResizeCubit(getIt<ImageResizer>()),
  );
}

/// The fastest engine the platform has, behind the one contract.
///
/// A phone and the web get the platform codec; a desktop gets the pure-Dart
/// one, which is also the fallback everywhere.
ImageCompressor _selectImageCompressor() {
  if (kIsWeb) return const FlutterImageCompressor();
  return switch (defaultTargetPlatform) {
    TargetPlatform.android ||
    TargetPlatform.iOS => const FlutterImageCompressor(),
    _ => const DartImageCompressor(),
  };
}

/// The video engine, where one exists.
///
/// Android runs Media3's Transformer and iOS runs AVFoundation, both over the
/// app's own channel. Windows and the web have no engine yet, and answer
/// honestly instead of pretending: the screen says so.
VideoProbe _selectVideoProbe() {
  if (kIsWeb) return WebVideoEngine();
  return switch (defaultTargetPlatform) {
    TargetPlatform.android ||
    TargetPlatform.iOS => const MethodChannelVideoProbe(),
    TargetPlatform.windows => FfmpegVideoEngine(),
    _ => const MissingVideoProbe(),
  };
}

VideoCompressor _selectVideoCompressor() {
  if (kIsWeb) return WebVideoEngine();
  return switch (defaultTargetPlatform) {
    TargetPlatform.android ||
    TargetPlatform.iOS => MethodChannelVideoCompressor(),
    TargetPlatform.windows => FfmpegVideoEngine(),
    _ => const MissingVideoCompressor(),
  };
}
