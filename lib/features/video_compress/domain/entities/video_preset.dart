import 'video_info.dart';

/// The four sizes a person actually picks between.
enum VideoPreset {
  original,
  high,
  medium,
  low;

  /// The number of lines this preset aims for: 720 means 720 high in
  /// landscape and 720 wide in portrait, which is how people read "720p", and
  /// it is the same reading the size list on the screen uses.
  int? get maxDimension => switch (this) {
    VideoPreset.original => null,
    VideoPreset.high => 1080,
    VideoPreset.medium => 720,
    VideoPreset.low => 480,
  };

  /// The video bitrate this preset aims for, in bits per second, or null when
  /// the preset keeps the source's own.
  int? get videoBitrate => switch (this) {
    VideoPreset.original => null,
    VideoPreset.high => 4000000,
    VideoPreset.medium => 2000000,
    VideoPreset.low => 900000,
  };

  /// The audio bitrate every preset uses: speech and music both survive it,
  /// and it is small next to the picture.
  static const int audioBitrate = 128000;

  /// The width and height this preset produces for [info], keeping the
  /// proportions and never upscaling.
  (int width, int height) targetSize(VideoInfo info) {
    final int? cap = maxDimension;
    final int shorter = info.width <= info.height ? info.width : info.height;
    if (cap == null || shorter <= cap) {
      return (info.width, info.height);
    }
    final double scale = cap / shorter;
    int even(double value) {
      final int rounded = value.round();
      return rounded.isEven ? rounded : rounded + 1;
    }

    return (even(info.width * scale), even(info.height * scale));
  }

  /// The bits per second the result should use, falling back to the source
  /// when the preset keeps the original.
  ///
  /// Never more than the source already uses: "compress" must not hand back a
  /// bigger file than it was given, which a preset aimed at a phone-sized
  /// bitrate would otherwise do to a small, already-tight video.
  int targetBitrate(VideoInfo info) {
    final int? source = info.bitrate;
    final int? wanted = videoBitrate;
    if (wanted == null) return source ?? 4000000;
    if (source == null || source <= 0) return wanted;
    return wanted < source ? wanted : source;
  }

  /// What the result should weigh, near enough to show before running.
  int estimatedBytes(VideoInfo info) {
    final int video = targetBitrate(info);
    final int audio = info.hasAudio ? audioBitrate : 0;
    return info.estimatedBytesAt(video + audio);
  }
}
