import '../../../../l10n/generated/app_localizations.dart';

/// Pure display helpers for history rows and detail sheets.
abstract final class HistoryFormatUtils {
  static const Set<String> _videoExtensions = <String>{
    'mp4',
    'mov',
    'mkv',
    'avi',
    'webm',
    'm4v',
    '3gp',
  };

  /// Returns the uppercase file extension (e.g. `PNG`, `WEBP`, `MP4`), or empty.
  static String extensionOf(String fileName) {
    final int dot = fileName.lastIndexOf('.');
    if (dot <= 0 || dot == fileName.length - 1) return '';
    final String ext = fileName.substring(dot + 1).trim();
    if (ext.length > 5) return '';
    return ext.toUpperCase();
  }

  /// True when the entry looks like a video file based on its extension.
  static bool isVideo(String fileName) {
    return _videoExtensions.contains(extensionOf(fileName).toLowerCase());
  }

  /// Truncates the middle of long filenames so the leading name and extension
  /// stay readable on a single line.
  static String middleEllipsis(String fileName, {int maxChars = 28}) {
    if (fileName.length <= maxChars) return fileName;
    final int dot = fileName.lastIndexOf('.');
    final bool hasExt = dot > 0 && fileName.length - dot <= 6;
    final String ext = hasExt ? fileName.substring(dot) : '';
    final int tailLength = hasExt ? ext.length + 4 : 6;
    final int headLength = (maxChars - tailLength - 1).clamp(
      6,
      fileName.length,
    );
    if (headLength + tailLength + 1 >= fileName.length) return fileName;
    final String head = fileName.substring(0, headLength);
    final String tail = fileName.substring(fileName.length - tailLength);
    return '$head…$tail';
  }

  /// Wraps a percentage string with LTR isolate marks so `%` never detaches in
  /// Arabic RTL sentences.
  static String formatPercent(int percent) => '\u2066$percent%\u2069';

  /// Formats a timestamp as localized relative day + HH:mm when recent.
  static String formatTimestamp(
    DateTime createdAt,
    AppLocalizations l10n, {
    DateTime? now,
  }) {
    final DateTime local = createdAt.toLocal();
    final DateTime reference = (now ?? DateTime.now()).toLocal();
    final DateTime today = DateTime(
      reference.year,
      reference.month,
      reference.day,
    );
    final DateTime entryDay = DateTime(local.year, local.month, local.day);
    final int dayDiff = today.difference(entryDay).inDays;

    String two(int value) => value.toString().padLeft(2, '0');
    final String time = '\u2066${two(local.hour)}:${two(local.minute)}\u2069';

    if (dayDiff == 0) return '${l10n.historyToday} · $time';
    if (dayDiff == 1) return '${l10n.historyYesterday} · $time';
    final String date =
        '\u2066${local.year}-${two(local.month)}-${two(local.day)}\u2069';
    return '$date · $time';
  }
}
