import '../../domain/entities/compressed_video.dart';
import '../../domain/entities/video_compression_settings.dart';
import '../../domain/entities/video_info.dart';
import '../../domain/entities/video_source.dart';
import '../../domain/services/video_compressor.dart';

/// Where the video screen is.
sealed class VideoCompressState {
  const VideoCompressState();
}

class VideoIdle extends VideoCompressState {
  const VideoIdle();
}

/// Reading the file to find out what it is.
class VideoProbing extends VideoCompressState {
  const VideoProbing();
}

/// Ready to compress, with the settings editable.
class VideoReady extends VideoCompressState {
  const VideoReady({
    required this.source,
    required this.info,
    required this.settings,
    this.interrupted = false,
  });

  final VideoSource source;
  final VideoInfo info;
  final VideoCompressionSettings settings;

  /// True when the last run was stopped because the app went to the
  /// background: the screen says so instead of looking as if nothing happened.
  final bool interrupted;
}

/// Working, at [progress] from 0 to 1.
class VideoRunning extends VideoCompressState {
  const VideoRunning({
    required this.source,
    required this.info,
    required this.settings,
    required this.progress,
  });

  final VideoSource source;
  final VideoInfo info;
  final VideoCompressionSettings settings;
  final double progress;
}

class VideoDone extends VideoCompressState {
  const VideoDone({
    required this.source,
    required this.info,
    required this.result,
  });

  final VideoSource source;
  final VideoInfo info;
  final CompressedVideo result;
}

class VideoFailed extends VideoCompressState {
  const VideoFailed({required this.code, this.source});

  final VideoFailureCode code;
  final VideoSource? source;
}
