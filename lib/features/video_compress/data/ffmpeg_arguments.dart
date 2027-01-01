import '../domain/entities/video_compression_settings.dart';
import '../domain/entities/video_info.dart';
import '../domain/entities/video_options.dart';
import '../domain/entities/video_preset.dart';

/// The FFmpeg arguments for a compression, as a pure function.
///
/// The picture is scaled to the chosen size, then either cut to the chosen
/// shape (crop) or fitted into it with black bars (pad), then encoded at the
/// chosen codec, bitrate and frame rate. Sound is copied at a smaller bitrate
/// or dropped.
List<String> buildVideoArguments({
  required VideoCompressionSettings settings,
  required VideoInfo info,
}) {
  final VideoOptions options = settings.options;
  // The preset is still a starting point: when the user has not chosen a size,
  // the preset's cap is the size.
  final int? presetCap =
      settings.customMaxDimension ?? settings.preset.maxDimension;
  // A preset caps the longest side (that is what its own maths does), while
  // the size list is read as "lines", so the two are applied differently.
  final (int, int) base;
  if (options.resolution == VideoResolution.original && presetCap != null) {
    // A preset caps the shorter side, so 720 means 1280x720 for a 16:9 video.
    final int shorter = info.width <= info.height ? info.width : info.height;
    final double scale = shorter > presetCap ? presetCap / shorter : 1;
    base = _evenPair(info.width * scale, info.height * scale);
  } else {
    base = options.sizeFor(info);
  }
  final (int width, int height) = options.shapeOf(base.$1, base.$2);
  final String filter = _filterFor(options, width, height);

  final int? targetBitrate = options.bitrateFor(info);
  final int bitrate =
      targetBitrate ??
      settings.customVideoBitrate ??
      settings.preset.targetBitrate(info);

  final int? audioBitrate = options.audioBitrate;
  final bool removeAudio =
      settings.removeAudio || options.audio == AudioOption.remove;
  final int? frameRate = options.frameRate == VideoFrameRate.original
      ? null
      : options.frameRateFor(info);

  return <String>[
    '-c:v',
    options.codec == VideoCodec.h265 ? 'libx265' : 'libx264',
    if (options.codec == VideoCodec.h264) ...<String>['-preset', 'medium'],
    '-b:v',
    '${(bitrate / 1000).round()}k',
    '-vf',
    filter,
    if (frameRate != null) ...<String>['-r', '$frameRate'],
    if (removeAudio)
      '-an'
    else ...<String>[
      '-c:a',
      'aac',
      '-b:a',
      '${((audioBitrate ?? VideoPreset.audioBitrate) / 1000).round()}k',
    ],
    '-movflags',
    '+faststart',
  ];
}

(int, int) _evenPair(double width, double height) {
  int even(double value) {
    final int rounded = value.round();
    return rounded.isEven ? rounded : rounded + 1;
  }

  return (even(width), even(height));
}

String _filterFor(VideoOptions options, int width, int height) {
  // Fit the whole picture inside the target box without distorting it, then
  // either cut what sticks out or fill the rest with black.
  final String fit =
      'scale=$width:$height:force_original_aspect_ratio=decrease';
  if (options.aspectRatio == VideoAspectRatio.original) return fit;
  if (options.aspectMode == AspectMode.crop) {
    return '$fit,crop=$width:$height';
  }
  return '$fit,pad=$width:$height:(ow-iw)/2:(oh-ih)/2:black';
}
