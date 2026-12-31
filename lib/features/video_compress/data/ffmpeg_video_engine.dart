/// The FFmpeg process engine, on the platforms that have processes.
library;

export 'ffmpeg_video_engine_stub.dart'
    if (dart.library.io) 'ffmpeg_video_engine_io.dart';
