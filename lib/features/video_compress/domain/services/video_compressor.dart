import '../entities/compressed_video.dart';
import '../entities/video_compression_settings.dart';
import '../entities/video_info.dart';
import '../entities/video_source.dart';

/// A compression that reports how far along it is, and can be stopped.
abstract interface class VideoCompressor {
  /// [onProgress] is called with 0 to 1. Cancelling throws
  /// [VideoCompressionCancelled].
  Future<CompressedVideo> compress({
    required VideoSource source,
    required VideoCompressionSettings settings,
    required VideoInfo info,
    required void Function(double progress) onProgress,
  });

  Future<void> cancel();
}

/// Thrown when the user stopped a compression on purpose.
class VideoCompressionCancelled implements Exception {
  const VideoCompressionCancelled();
}

/// Why a video could not be probed or compressed.
enum VideoFailureCode {
  unreadable,
  unsupported,
  engineMissing,
  failed,

  /// There is not enough room on the device for the result.
  notEnoughSpace,
}

class VideoFailure implements Exception {
  const VideoFailure(this.code, {this.detail});

  final VideoFailureCode code;
  final String? detail;

  @override
  String toString() =>
      'VideoFailure(${code.name}${detail == null ? '' : ': $detail'})';
}
