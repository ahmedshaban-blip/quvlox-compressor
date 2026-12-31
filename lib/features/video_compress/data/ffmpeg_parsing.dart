import 'dart:convert';

import '../domain/entities/video_info.dart';

/// Reads what ffprobe says about a file.
///
/// Pure, so it is tested here without a process: the shapes are what ffprobe
/// actually prints (`-print_format json -show_format -show_streams`).
VideoInfo? parseFfprobeJson(String json) {
  final Object? decoded = jsonDecode(json);
  if (decoded is! Map<String, Object?>) return null;

  final Object? streams = decoded['streams'];
  if (streams is! List) return null;

  Map<String, Object?>? video;
  bool hasAudio = false;
  for (final Object? item in streams) {
    if (item is! Map<String, Object?>) continue;
    final Object? type = item['codec_type'];
    if (type == 'video' && video == null) video = item;
    if (type == 'audio') hasAudio = true;
  }
  if (video == null) return null;

  final int width = _int(video['width']);
  final int height = _int(video['height']);
  if (width <= 0 || height <= 0) return null;

  // A phone video can carry a rotation the encoder did not bake in: report the
  // size a person sees, so a preset caps the side they see.
  final int rotation = _int(_sideDataRotation(video));
  final bool swap = rotation == 90 || rotation == 270;

  final Object? format = decoded['format'];
  final Map<String, Object?> formatMap = format is Map<String, Object?>
      ? format
      : <String, Object?>{};
  final double seconds = double.tryParse('${formatMap['duration'] ?? ''}') ?? 0;

  return VideoInfo(
    duration: Duration(milliseconds: (seconds * 1000).round()),
    width: swap ? height : width,
    height: swap ? width : height,
    bitrate: int.tryParse('${formatMap['bit_rate'] ?? ''}'),
    codec: video['codec_name'] as String?,
    hasAudio: hasAudio,
  );
}

int _int(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? 0;
}

Object? _sideDataRotation(Map<String, Object?> video) {
  final Object? sideData = video['side_data_list'];
  if (sideData is! List) return null;
  for (final Object? item in sideData) {
    if (item is Map<String, Object?> && item.containsKey('rotation')) {
      return item['rotation'];
    }
  }
  return null;
}

/// Reads one line of `-progress pipe:1` output and turns it into a fraction.
///
/// ffmpeg prints `out_time_ms=` in microseconds (the name is a lie) and
/// `out_time_us=` in newer builds; both are handled, and anything that is not
/// one of those lines returns null.
double? parseProgressLine(String line, Duration total) {
  final int equals = line.indexOf('=');
  if (equals <= 0) return null;
  final String key = line.substring(0, equals).trim();
  final String value = line.substring(equals + 1).trim();
  if (key != 'out_time_ms' && key != 'out_time_us' && key != 'out_time') {
    return null;
  }
  if (total.inMicroseconds <= 0) return null;

  final int? micros;
  if (key == 'out_time') {
    // out_time is HH:MM:SS.micro
    final List<String> parts = value.split(':');
    if (parts.length != 3) return null;
    final double seconds =
        (double.tryParse(parts[0]) ?? 0) * 3600 +
        (double.tryParse(parts[1]) ?? 0) * 60 +
        (double.tryParse(parts[2]) ?? 0);
    micros = (seconds * 1000000).round();
  } else {
    micros = int.tryParse(value);
  }
  if (micros == null || micros < 0) return null;
  return (micros / total.inMicroseconds).clamp(0.0, 1.0);
}
