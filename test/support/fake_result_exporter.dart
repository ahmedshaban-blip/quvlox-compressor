import 'dart:typed_data';

import 'package:quvlox_compressor/features/result/domain/services/result_exporter.dart';

/// An exporter whose answers the test decides.
class FakeResultExporter implements ResultExporter {
  FakeResultExporter({
    this.saveOutcome = SaveOutcome.saved,
    this.shareReturns = true,
    this.throwOnSave = false,
    this.throwOnShare = false,
  });

  final SaveOutcome saveOutcome;
  final bool shareReturns;
  final bool throwOnSave;
  final bool throwOnShare;

  int saves = 0;
  int shares = 0;
  String? lastFileName;
  String? lastMimeType;

  @override
  Future<SaveOutcome> save({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    saves++;
    lastFileName = fileName;
    lastMimeType = mimeType;
    if (throwOnSave) throw StateError('save failed');
    return saveOutcome;
  }

  @override
  Future<SaveOutcome> saveVideo({
    required String fileName,
    String? path,
    Uint8List? bytes,
    String mimeType = 'video/mp4',
  }) async {
    saves++;
    lastFileName = fileName;
    lastMimeType = mimeType;
    if (throwOnSave) throw StateError('save failed');
    return saveOutcome;
  }

  @override
  Future<bool> shareVideo({
    required String fileName,
    String? path,
    Uint8List? bytes,
    String mimeType = 'video/mp4',
  }) async {
    shares++;
    lastFileName = fileName;
    if (throwOnShare) throw StateError('share failed');
    return shareReturns;
  }

  @override
  Future<bool> share({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    shares++;
    lastFileName = fileName;
    if (throwOnShare) throw StateError('share failed');
    return shareReturns;
  }
}
