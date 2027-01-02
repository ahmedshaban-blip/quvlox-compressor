import '../entities/cache_summary.dart';

/// Measures and clears the app's own temporary cache directory safely.
abstract interface class CacheStorageService {
  Future<CacheSummary> measure();
  Future<CacheSummary> clear();
}
