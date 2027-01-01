import 'dart:typed_data';

/// What came of asking the platform to save a file.
enum SaveOutcome {
  /// It landed: in the gallery, on disk, or as a browser download.
  saved,

  /// The user closed the dialog without choosing a place.
  cancelled,

  /// The gallery permission was refused. The screen offers Share instead.
  permissionDenied,

  /// It was tried and did not work.
  failed,
}

/// Hands a finished file to the user: saves it, or passes it to the system
/// share sheet.
///
/// Saving means the gallery on a phone, a browser download on the web, and a
/// save dialog on a desktop.
abstract interface class ResultExporter {
  Future<SaveOutcome> save({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  });

  /// Saves a finished video. The path is what a phone and a desktop have; the
  /// bytes are what the web has.
  Future<SaveOutcome> saveVideo({
    required String fileName,
    String? path,
    Uint8List? bytes,
    String mimeType = 'video/mp4',
  });

  /// Shares a finished video, from its path or its bytes.
  Future<bool> shareVideo({
    required String fileName,
    String? path,
    Uint8List? bytes,
    String mimeType = 'video/mp4',
  });

  /// True when the platform reports the share went through, false when it was
  /// dismissed or is unavailable.
  Future<bool> share({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  });
}
