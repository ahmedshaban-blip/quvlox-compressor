import 'default_compression_preferences.dart';

/// Validates and sanitizes output filename suffixes inserted before the file
/// extension (e.g. `photo_compressed.jpg`).
abstract final class FilenameSuffixSanitizer {
  static const int maxLength = 24;
  static final RegExp _invalidChars = RegExp(r'[\\/:*?"<>|\x00-\x1F]');

  /// Returns the trimmed valid suffix, or `null` when empty, too long, or
  /// containing forbidden filesystem characters.
  static String? validate(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.length > maxLength) return null;
    if (_invalidChars.hasMatch(trimmed)) return null;
    return trimmed;
  }

  /// Returns a guaranteed safe suffix, falling back to
  /// [CompressionDefaults.defaultFilenameSuffix] if [raw] is invalid.
  static String sanitizeOrDefault(String? raw) {
    if (raw == null) return CompressionDefaults.defaultFilenameSuffix;
    return validate(raw) ?? CompressionDefaults.defaultFilenameSuffix;
  }

  /// Inserts [suffix] before the last extension dot of [fileName].
  static String apply(String fileName, String suffix) {
    final String safeSuffix = sanitizeOrDefault(suffix);
    final int dot = fileName.lastIndexOf('.');
    if (dot <= 0) return '$fileName$safeSuffix';
    final String stem = fileName.substring(0, dot);
    final String ext = fileName.substring(dot);
    if (stem.endsWith(safeSuffix)) return fileName;
    return '$stem$safeSuffix$ext';
  }
}
