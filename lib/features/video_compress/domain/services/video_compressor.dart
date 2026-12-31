import '../entities/video_compression_settings.dart';
import '../entities/video_info.dart';

/// A compression that reports how far along it is, and can be stopped.
abstract interface class VideoCompressor {
  /// Returns the path of the new file. [onProgress] is called with 0 to 1.
  /// Cancelling throws [VideoCompressionCancelled].
  Future<String> compress({
    required String sourcePath,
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
