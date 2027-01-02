import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/core/preferences/default_compression_preferences.dart';
import 'package:quvlox_compressor/features/settings/data/shared_preferences_settings_store.dart';
import 'package:quvlox_compressor/features/settings/presentation/logic/preferences_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PreferencesCubit & SharedPreferencesSettingsStore', () {
    test('returns safe defaults when storage is empty or corrupted', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'settings.image.quality': 999,
        'settings.image.format': 'invalid_fmt',
        'settings.image.maxDimension': 123,
        'settings.video.preset': 'ultra_unknown',
        'settings.video.codec': 'vp99',
        'settings.output.filenameSuffix': 'bad/name',
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final SharedPreferencesSettingsStore store =
          SharedPreferencesSettingsStore(prefs);
      final PreferencesCubit cubit = PreferencesCubit(store);

      expect(cubit.state.image.quality, 100);
      expect(cubit.state.image.formatName, 'jpeg');
      expect(cubit.state.image.maxDimension, isNull);
      expect(cubit.state.video.presetName, 'medium');
      expect(cubit.state.video.codecName, 'h264');
      expect(cubit.state.filenameSuffix, '_compressed');
      await cubit.close();
    });

    test('persists image, video, batch defaults and resets cleanly', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final SharedPreferencesSettingsStore store =
          SharedPreferencesSettingsStore(prefs);
      final PreferencesCubit cubit = PreferencesCubit(store);

      await cubit.updateImageDefaults(
        const DefaultImagePreferences(
          quality: 65,
          formatName: 'webp',
          maxDimension: 1080,
          keepMetadata: true,
        ),
      );
      await cubit.updateVideoDefaults(
        const DefaultVideoPreferences(
          presetName: 'low',
          codecName: 'h265',
          audioOptionName: 'reduce',
          frameRateName: 'fps30',
        ),
      );
      await cubit.updateBatchDefaults(
        const DefaultBatchPreferences(
          continueOnError: false,
          applyDefaultImageSettings: false,
          cleanupTempFilesAfterSave: false,
        ),
      );
      final bool savedSuffix = await cubit.updateFilenameSuffix('_opt');
      final bool rejectedSuffix = await cubit.updateFilenameSuffix('a/b');

      expect(savedSuffix, isTrue);
      expect(rejectedSuffix, isFalse);

      final CompressionDefaults reloaded = store.readCompressionDefaults();
      expect(reloaded.image.quality, 65);
      expect(reloaded.image.formatName, 'webp');
      expect(reloaded.image.maxDimension, 1080);
      expect(reloaded.image.keepMetadata, isTrue);
      expect(reloaded.video.presetName, 'low');
      expect(reloaded.video.codecName, 'h265');
      expect(reloaded.video.audioOptionName, 'reduce');
      expect(reloaded.video.frameRateName, 'fps30');
      expect(reloaded.batch.continueOnError, isFalse);
      expect(reloaded.batch.applyDefaultImageSettings, isFalse);
      expect(reloaded.batch.cleanupTempFilesAfterSave, isFalse);
      expect(reloaded.filenameSuffix, '_opt');

      await cubit.resetAll();
      expect(cubit.state, const CompressionDefaults());
      expect(store.readCompressionDefaults(), const CompressionDefaults());
      await cubit.close();
    });
  });
}
