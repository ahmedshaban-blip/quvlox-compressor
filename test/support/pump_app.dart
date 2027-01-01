import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/app/app.dart';
import 'package:quvlox_compressor/features/history/presentation/logic/history_cubit.dart';
import 'package:quvlox_compressor/features/image_compress/data/dart_image_compressor.dart';
import 'package:quvlox_compressor/features/image_compress/domain/services/image_compressor.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_info.dart';
import 'package:quvlox_compressor/features/media_pick/domain/services/media_picker.dart';
import 'package:quvlox_compressor/features/video_compress/domain/services/video_compressor.dart';
import 'package:quvlox_compressor/features/video_compress/domain/services/video_probe.dart';
import 'package:quvlox_compressor/features/media_pick/presentation/logic/pick_image_cubit.dart';
import 'package:quvlox_compressor/features/result/domain/services/result_exporter.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_theme_mode.dart';
import 'package:quvlox_compressor/features/settings/presentation/logic/language_cubit.dart';
import 'package:quvlox_compressor/features/settings/presentation/logic/theme_cubit.dart';

import 'dart:typed_data';

import 'fake_history_repository.dart';
import 'fake_video_engines.dart';
import 'fake_media_picker.dart';
import 'fake_settings_store.dart';

/// Pumps the whole app at a given window size, in a given language, with a
/// picker and an engine the test controls.
///
/// Returns the store, so a test can check that a choice was written down and
/// would survive a restart.
Future<FakeSettingsStore> pumpApp(
  WidgetTester tester, {
  Size size = const Size(400, 800),
  AppLanguage language = AppLanguage.arabic,
  AppThemeMode mode = AppThemeMode.light,
  MediaPicker? picker,
  ImageCompressor? compressor,
  ResultExporter? exporter,
  FakeHistoryRepository? history,
  VideoProbe? videoProbe,
  VideoCompressor? videoEngine,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final FakeSettingsStore store = FakeSettingsStore(
    language: language,
    mode: mode,
  );
  await tester.pumpWidget(
    QuvloxCompressorApp(
      themeCubit: ThemeCubit(store),
      languageCubit: LanguageCubit(store),
      pickImageCubit: PickImageCubit(picker ?? FakeMediaPicker()),
      imageCompressor: compressor ?? const DartImageCompressor(),
      resultExporter: exporter ?? const _NoopExporter(),
      historyCubit: HistoryCubit(history ?? FakeHistoryRepository())..load(),
      mediaPicker: picker ?? FakeMediaPicker(),
      videoProbe:
          videoProbe ??
          FakeVideoProbe(
            info: const VideoInfo(
              duration: Duration(seconds: 5),
              width: 640,
              height: 480,
            ),
          ),
      videoCompressor: videoEngine ?? FakeVideoEngine(),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

/// An exporter that does nothing, for tests that do not touch save or share.
class _NoopExporter implements ResultExporter {
  const _NoopExporter();

  @override
  Future<SaveOutcome> save({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async => SaveOutcome.cancelled;

  @override
  Future<SaveOutcome> saveVideo({
    required String fileName,
    String? path,
    Uint8List? bytes,
    String mimeType = 'video/mp4',
  }) async => SaveOutcome.cancelled;

  @override
  Future<bool> shareVideo({
    required String fileName,
    String? path,
    Uint8List? bytes,
    String mimeType = 'video/mp4',
  }) async => false;

  @override
  Future<bool> share({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async => false;
}
