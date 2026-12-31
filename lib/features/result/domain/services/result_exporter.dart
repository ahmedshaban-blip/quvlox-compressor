import 'dart:typed_data';

/// What came of asking the platform to save a file.
enum SaveOutcome {
  /// The file was written, or the browser started its download.
  saved,

  /// The user closed the dialog without choosing a place.
  cancelled,
}

/// Hands a finished file to the user: saves it somewhere they choose, or
/// passes it to the system share sheet.
abstract interface class ResultExporter {
  Future<SaveOutcome> save({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  });

  /// True when the platform reports the share went through, false when it was
  /// dismissed or is unavailable.
  Future<bool> share({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  });
}
