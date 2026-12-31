import '../domain/entities/compressed_video.dart';
import '../domain/entities/video_compression_settings.dart';
import '../domain/entities/video_info.dart';
import '../domain/entities/video_source.dart';
import '../domain/services/video_compressor.dart';
import '../domain/services/video_probe.dart';

/// Where there is no process to run, there is no FFmpeg engine.
///
/// The web build uses this: it has no file system and no processes, and its
/// own engine is WebCodecs, which is not written yet.
class FfmpegVideoEngine implements VideoProbe, VideoCompressor {
  const FfmpegVideoEngine();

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
