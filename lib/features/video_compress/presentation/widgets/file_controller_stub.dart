import 'package:video_player/video_player.dart';

/// No file system: the caller should have handed bytes instead.
VideoPlayerController openFileController(String path) =>
    throw UnsupportedError('no file system');
