import '../domain/entities/compressed_video.dart';
import '../domain/entities/video_compression_settings.dart';
import '../domain/entities/video_info.dart';
import '../domain/entities/video_source.dart';
import '../domain/services/video_compressor.dart';
import '../domain/services/video_probe.dart';

/// Stands in on a platform whose engine is not written yet.
///
/// It fails with `engineMissing`, which the screen turns into "not available
/// on this platform yet". A platform gets its real engine here, never a
/// pretend success.
class MissingVideoProbe implements VideoProbe {
  const MissingVideoProbe();

  @override
  Future<VideoInfo> probe(VideoSource source) async =>
      throw const VideoFailure(VideoFailureCode.engineMissing);
}

class MissingVideoCompressor implements VideoCompressor {
  const MissingVideoCompressor();

  @override
  Future<CompressedVideo> compress({
    required VideoSource source,
    required VideoCompressionSettings settings,
    required VideoInfo info,
    required void Function(double progress) onProgress,
  }) async => throw const VideoFailure(VideoFailureCode.engineMissing);

  @override
  Future<void> cancel() async {}
}
