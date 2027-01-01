import 'video_info.dart';

/// The size list a person picks from, in the words they use for it.
enum VideoResolution {
  original,
  p1080,
  p720,
  p480,
  p360,
  custom;

  /// The number of lines this choice aims for: 720 means 720 high in
  /// landscape and 720 wide in portrait, which is how people read "720p". The
  /// source is never enlarged to reach it.
  int? get shortestSide => switch (this) {
    VideoResolution.original => null,
    VideoResolution.p1080 => 1080,
    VideoResolution.p720 => 720,
    VideoResolution.p480 => 480,
    VideoResolution.p360 => 360,
    VideoResolution.custom => null,
  };
}

/// The shape the result should have, and what to do with the parts of the
/// picture that do not fit.
enum VideoAspectRatio {
  original(0),
  r16x9(16 / 9),
  r9x16(9 / 16),
  r1x1(1),
  r4x5(4 / 5);

  const VideoAspectRatio(this.value);

  /// Width divided by height, or 0 for "whatever the source is".
  final double value;
}

/// What happens to the picture outside the chosen shape.
enum AspectMode {
  /// Fill the shape and cut off the edges: nothing is squashed.
  crop,

  /// Fit the whole picture inside the shape and fill the rest with black.
  pad,
}

/// The frame rates offered, never above what the source already has.
enum VideoFrameRate {
  original(0),
  fps60(60),
  fps30(30),
  fps24(24);

  const VideoFrameRate(this.value);

  final int value;
}

/// The codecs offered. H.265 only when the device can encode it, which the
/// engine answers for itself.
enum VideoCodec { h264, h265 }

/// What to do with the sound.
enum AudioOption {
  keep,

  /// Keep the audio but at a smaller bitrate.
  reduce,
  remove,
}

/// Everything the video screen can ask for, beyond the preset.
///
/// The maths lives here rather than in the widgets so it can be tested without
/// a screen: what size the result really is, whether the picture is cut or
/// padded, and what bitrate a target size works out to.
class VideoOptions {
  const VideoOptions({
    this.resolution = VideoResolution.original,
    this.customLongestSide,
    this.aspectRatio = VideoAspectRatio.original,
    this.aspectMode = AspectMode.crop,
    this.frameRate = VideoFrameRate.original,
    this.codec = VideoCodec.h264,
    this.audio = AudioOption.keep,
    this.targetSizeMb,
  });

  final VideoResolution resolution;
  final int? customLongestSide;
  final VideoAspectRatio aspectRatio;
  final AspectMode aspectMode;
  final VideoFrameRate frameRate;
  final VideoCodec codec;
  final AudioOption audio;

  /// When set, the bitrate is worked out from this instead of the preset.
  final int? targetSizeMb;

  /// The shorter side the result should have, or null to keep the source.
  int? get shortestSide => resolution == VideoResolution.custom
      ? customLongestSide
      : resolution.shortestSide;

  /// The frame rate to encode at: the choice, capped at the source's own so a
  /// compression never invents frames that were never there.
  int frameRateFor(VideoInfo info) {
    final int source = info.frameRate ?? 0;
    final int wanted = frameRate.value;
    if (wanted == 0) return source;
    if (source <= 0) return wanted;
    return wanted < source ? wanted : source;
  }

  /// The size of the result: the source scaled to the chosen longest side,
  /// then cut or padded to the chosen shape. Both numbers are even, because
  /// encoders want that.
  (int, int) sizeFor(VideoInfo info) {
    final int sourceWidth = info.width;
    final int sourceHeight = info.height;
    final int? cap = shortestSide;
    final int shorter = sourceWidth <= sourceHeight
        ? sourceWidth
        : sourceHeight;
    final double scale = cap == null || shorter <= cap ? 1 : cap / shorter;

    return shapeOf(_even(sourceWidth * scale), _even(sourceHeight * scale));
  }

  /// The chosen shape applied to a size: cut to fill, or padded to fit. Both
  /// numbers come back even, because encoders want that.
  (int, int) shapeOf(int width, int height) {
    double shapedWidth = width.toDouble();
    double shapedHeight = height.toDouble();
    final double shape = aspectRatio.value;
    if (shape > 0) {
      // Fit the picture inside the shape, then either fill (crop) or keep the
      // letterbox (pad).
      final double current = shapedWidth / shapedHeight;
      if (current > shape) {
        if (aspectMode == AspectMode.crop) {
          shapedWidth = shapedHeight * shape;
        } else {
          shapedHeight = shapedWidth / shape;
        }
      } else if (current < shape) {
        if (aspectMode == AspectMode.crop) {
          shapedHeight = shapedWidth / shape;
        } else {
          shapedWidth = shapedHeight * shape;
        }
      }
    }

    return (_even(shapedWidth), _even(shapedHeight));
  }

  /// The video bitrate to aim for, or null to leave the preset's own alone.
  ///
  /// A target size is the whole file, so the audio is taken out of it first.
  int? bitrateFor(VideoInfo info) {
    final int? targetMb = targetSizeMb;
    if (targetMb == null || targetMb <= 0) return null;
    final int seconds = info.duration.inSeconds;
    if (seconds <= 0) return null;
    final int totalBits = targetMb * 8 * 1024 * 1024;
    final int audioBits = audio == AudioOption.remove ? 0 : 128000;
    final int videoBits = totalBits - audioBits * seconds;
    if (videoBits <= 0) return 0;
    return videoBits ~/ seconds;
  }

  /// The audio bitrate to ask for, or null to keep the source's.
  int? get audioBitrate => switch (audio) {
    AudioOption.keep => null,
    AudioOption.reduce => 64000,
    AudioOption.remove => 0,
  };

  VideoOptions copyWith({
    VideoResolution? resolution,
    int? customLongestSide,
    VideoAspectRatio? aspectRatio,
    AspectMode? aspectMode,
    VideoFrameRate? frameRate,
    VideoCodec? codec,
    AudioOption? audio,
    int? targetSizeMb,
    bool clearTargetSize = false,
    bool clearCustomLongestSide = false,
  }) {
    return VideoOptions(
      resolution: resolution ?? this.resolution,
      customLongestSide: clearCustomLongestSide
          ? null
          : (customLongestSide ?? this.customLongestSide),
      aspectRatio: aspectRatio ?? this.aspectRatio,
      aspectMode: aspectMode ?? this.aspectMode,
      frameRate: frameRate ?? this.frameRate,
      codec: codec ?? this.codec,
      audio: audio ?? this.audio,
      targetSizeMb: clearTargetSize
          ? null
          : (targetSizeMb ?? this.targetSizeMb),
    );
  }

  int _even(double value) {
    final int rounded = value.round();
    return rounded.isEven ? rounded : rounded + 1;
  }
}
