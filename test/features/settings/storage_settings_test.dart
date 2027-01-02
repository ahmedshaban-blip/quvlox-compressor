import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/core/preferences/filename_suffix_sanitizer.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/cache_summary.dart';
import 'package:quvlox_compressor/features/settings/domain/services/cache_storage_service.dart';
import 'package:quvlox_compressor/features/settings/presentation/logic/storage_settings_cubit.dart';

class _FakeCacheStorageService implements CacheStorageService {
  _FakeCacheStorageService(this.initialBytes);

  int initialBytes;
  bool clearCalled = false;

  @override
  Future<CacheSummary> measure() async => CacheSummary(bytes: initialBytes);

  @override
  Future<CacheSummary> clear() async {
    clearCalled = true;
    initialBytes = 0;
    return const CacheSummary(bytes: 0);
  }
}

void main() {
  group('FilenameSuffixSanitizer', () {
    test('rejects empty, overly long, and invalid filesystem chars', () {
      expect(FilenameSuffixSanitizer.validate('   '), isNull);
      expect(FilenameSuffixSanitizer.validate('a/b'), isNull);
      expect(FilenameSuffixSanitizer.validate('a\\b'), isNull);
      expect(FilenameSuffixSanitizer.validate('a*b'), isNull);
      expect(FilenameSuffixSanitizer.validate('a' * 25), isNull);
      expect(FilenameSuffixSanitizer.validate(' _small '), '_small');
    });

    test('applies suffix before extension without duplicating', () {
      expect(
        FilenameSuffixSanitizer.apply('photo.jpg', '_compressed'),
        'photo_compressed.jpg',
      );
      expect(
        FilenameSuffixSanitizer.apply('photo_compressed.jpg', '_compressed'),
        'photo_compressed.jpg',
      );
      expect(FilenameSuffixSanitizer.apply('README', '_opt'), 'README_opt');
    });
  });

  group('StorageSettingsCubit', () {
    test('measures cache and reports empty vs cleared feedback', () async {
      final _FakeCacheStorageService service = _FakeCacheStorageService(2048);
      final StorageSettingsCubit cubit = StorageSettingsCubit(service);

      await cubit.loadCacheSize();
      expect(cubit.state.cacheBytes, 2048);

      await cubit.clearCache();
      expect(service.clearCalled, isTrue);
      expect(cubit.state.cacheBytes, 0);
      expect(cubit.state.feedback, StorageFeedback.cacheCleared);

      await cubit.clearCache();
      expect(cubit.state.feedback, StorageFeedback.cacheAlreadyEmpty);
      await cubit.close();
    });
  });
}
