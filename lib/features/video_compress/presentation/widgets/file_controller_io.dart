import 'dart:io';

import 'package:video_player/video_player.dart';

/// A player controller for a file on this device.
VideoPlayerController openFileController(String path) =>
    VideoPlayerController.file(File(path));
