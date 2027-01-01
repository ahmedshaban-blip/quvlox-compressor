import '../entities/video_info.dart';
import '../entities/video_source.dart';

/// Reads what a video is, so the presets can say what they will produce.
abstract interface class VideoProbe {
  Future<VideoInfo> probe(VideoSource source);
}
