import 'package:equatable/equatable.dart';

/// What a video file is, before anything is done to it.
class VideoInfo extends Equatable {
  const VideoInfo({
    required this.duration,
    required this.width,
    required this.height,
    this.codec,
    this.bitrate,
    this.frameRate,
    this.hasAudio = true,
  });

  final Duration duration;
  final int width;
  final int height;

  /// The codec name the platform reported, when it reports one.
  final String? codec;

  /// Bits per second, when the platform reports it.
  final int? bitrate;

  /// Frames per second, when the probe could read it.
  final int? frameRate;

  final bool hasAudio;

  bool get isLandscape => width >= height;

  int get longestSide => isLandscape ? width : height;

  /// The size the file would be at [bitsPerSecond], which is what the preset
  /// picker shows before anything runs.
  int estimatedBytesAt(int bitsPerSecond) =>
      (duration.inMilliseconds / 1000 * bitsPerSecond / 8).round();

  @override
  List<Object?> get props => <Object?>[
    duration,
    frameRate,
    width,
    height,
    codec,
    bitrate,
    hasAudio,
  ];
}
