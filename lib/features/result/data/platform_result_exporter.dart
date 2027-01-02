import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/preferences/default_compression_preferences.dart';
import '../../../core/preferences/filename_suffix_sanitizer.dart';
import '../domain/services/result_exporter.dart';

/// Save and share through the platform's own surfaces.
///
/// On a phone, saving means the gallery, and only the add-only photo
/// permission is involved: on Android the file goes in through MediaStore,
/// which needs no permission from API 29 up, and on iOS the add-only
/// description in the plist covers it. Nothing here ever reads the library.
/// Elsewhere there is no gallery, so the web gets a download and a desktop
/// gets a save dialog.
class PlatformResultExporter implements ResultExporter {
  const PlatformResultExporter({this.defaultsProvider});

  final CompressionDefaultsProvider? defaultsProvider;

  String _applySuffix(String fileName) {
    final String suffix =
        defaultsProvider?.readCompressionDefaults().filenameSuffix ??
        CompressionDefaults.defaultFilenameSuffix;
    return FilenameSuffixSanitizer.apply(fileName, suffix);
  }

  bool get _hasGallery {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  @override
  Future<SaveOutcome> save({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    final String outputName = _applySuffix(fileName);
    if (_hasGallery) return _saveToGallery(bytes, outputName);
    return _saveToDisk(bytes, outputName, mimeType);
  }

  Future<SaveOutcome> _saveToGallery(Uint8List bytes, String fileName) async {
    try {
      // gal takes the name without its extension and detects the format from
      // the bytes themselves.
      await Gal.putImageBytes(bytes, name: _withoutExtension(fileName));
      return SaveOutcome.saved;
    } on GalException catch (error) {
      return switch (error.type) {
        GalExceptionType.permissionDenied => SaveOutcome.permissionDenied,
        GalExceptionType.notEnoughSpace ||
        GalExceptionType.notSupportedFormat ||
        GalExceptionType.unexpected => SaveOutcome.failed,
      };
    }
  }

  Future<SaveOutcome> _saveToDisk(
    Uint8List bytes,
    String fileName,
    String mimeType,
  ) async {
    final Uri? location = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
    );
    if (location != null) return SaveOutcome.saved;
    // On the web the "save" is a browser download: there is no dialog to
    // cancel and the plugin reports no location, so a call that returned
    // without throwing means the download started.
    return kIsWeb ? SaveOutcome.saved : SaveOutcome.cancelled;
  }

  String _withoutExtension(String fileName) {
    final int dot = fileName.lastIndexOf('.');
    return dot > 0 ? fileName.substring(0, dot) : fileName;
  }

  @override
  Future<SaveOutcome> saveVideo({
    required String fileName,
    String? path,
    Uint8List? bytes,
    String mimeType = 'video/mp4',
  }) async {
    final String outputName = _applySuffix(fileName);
    if (_hasGallery) {
      if (path == null) return SaveOutcome.failed;
      try {
        // gal takes the path and reads the format from the file itself.
        await Gal.putVideo(path);
        return SaveOutcome.saved;
      } on GalException catch (error) {
        return switch (error.type) {
          GalExceptionType.permissionDenied => SaveOutcome.permissionDenied,
          GalExceptionType.notEnoughSpace ||
          GalExceptionType.notSupportedFormat ||
          GalExceptionType.unexpected => SaveOutcome.failed,
        };
      }
    }
    final Uint8List? payload = bytes ?? await _read(path);
    if (payload == null) return SaveOutcome.failed;
    return _saveToDisk(payload, outputName, mimeType);
  }

  @override
  Future<bool> shareVideo({
    required String fileName,
    String? path,
    Uint8List? bytes,
    String mimeType = 'video/mp4',
  }) async {
    final XFile file;
    if (path != null && !kIsWeb) {
      file = XFile(path, mimeType: mimeType, name: fileName);
    } else {
      final Uint8List? payload = bytes ?? await _read(path);
      if (payload == null) return false;
      file = XFile.fromData(payload, mimeType: mimeType, name: fileName);
    }
    final ShareResult result = await SharePlus.instance.share(
      ShareParams(files: <XFile>[file]),
    );
    return result.status == ShareResultStatus.success;
  }

  Future<Uint8List?> _read(String? path) async {
    if (path == null) return null;
    try {
      return await File(path).readAsBytes();
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<bool> share({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    final ShareResult result = await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[
          XFile.fromData(bytes, mimeType: mimeType, name: fileName),
        ],
      ),
    );
    return result.status == ShareResultStatus.success;
  }
}
