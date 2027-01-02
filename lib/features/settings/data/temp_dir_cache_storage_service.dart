import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/entities/cache_summary.dart';
import '../domain/services/cache_storage_service.dart';

/// Measures and clears files inside the app's own temporary directory.
/// Never touches gallery media, user documents, or saved preferences.
class TempDirCacheStorageService implements CacheStorageService {
  const TempDirCacheStorageService();

  @override
  Future<CacheSummary> measure() async {
    if (kIsWeb) return const CacheSummary(bytes: 0);
    try {
      final Directory dir = await getTemporaryDirectory();
      if (!await dir.exists()) return const CacheSummary(bytes: 0);
      final int total = await _directoryBytes(dir);
      return CacheSummary(bytes: total);
    } on Object {
      return const CacheSummary(bytes: 0);
    }
  }

  @override
  Future<CacheSummary> clear() async {
    if (kIsWeb) return const CacheSummary(bytes: 0);
    try {
      final Directory dir = await getTemporaryDirectory();
      if (!await dir.exists()) return const CacheSummary(bytes: 0);
      await for (final FileSystemEntity entity in dir.list(
        followLinks: false,
      )) {
        try {
          await entity.delete(recursive: true);
        } on FileSystemException {
          // Skip files locked by the OS or currently in use.
        }
      }
      return await measure();
    } on Object {
      return const CacheSummary(bytes: 0);
    }
  }

  Future<int> _directoryBytes(Directory dir) async {
    int total = 0;
    try {
      await for (final FileSystemEntity entity in dir.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is File) {
          try {
            total += await entity.length();
          } on FileSystemException {
            // Skip unreadable transient files.
          }
        }
      }
    } on FileSystemException {
      return total;
    }
    return total;
  }
}
