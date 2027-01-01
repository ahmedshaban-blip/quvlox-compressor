import '../domain/entities/compressed_video.dart';
import '../domain/entities/video_compression_settings.dart';
import '../domain/entities/video_info.dart';
import '../domain/entities/video_source.dart';
import '../domain/services/video_compressor.dart';
import '../domain/services/video_probe.dart';

/// There is no browser here, so there is no browser engine.
class WebVideoEngine implements VideoProbe, VideoCompressor {
  const WebVideoEngine();

  @override
  Future<VideoInfo> probe(VideoSource source) async =>
      throw const VideoFailure(VideoFailureCode.engineMissing);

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
