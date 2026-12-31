import 'package:flutter/services.dart';

import '../domain/entities/video_info.dart';
import '../domain/entities/video_source.dart';
import '../domain/services/video_compressor.dart';
import '../domain/services/video_probe.dart';

/// Asks the platform what a video is, over one channel shared with the
/// compressor.
///
/// The platform answers in its own numbers: a duration in milliseconds, a
/// resolution already turned the right way up, and a codec name when it knows
/// one. An error code comes back as a [VideoFailure] the screen can translate.
class MethodChannelVideoProbe implements VideoProbe {
  const MethodChannelVideoProbe();

  static const MethodChannel channel = MethodChannel('quvlox/video');

  @override
  Future<VideoInfo> probe(VideoSource source) async {
    final String? path = source.path;
    if (path == null) {
      // The web has no path and no platform channel; its probe is its own.
      throw const VideoFailure(VideoFailureCode.engineMissing);
    }
    try {
      final Map<String, Object?>? reply = await channel
          .invokeMapMethod<String, Object?>('probe', <String, Object?>{
            'path': path,
          });
      if (reply == null) {
        throw const VideoFailure(VideoFailureCode.unreadable);
      }
      return VideoInfo(
        duration: Duration(
          milliseconds: (reply['durationMs'] as num?)?.toInt() ?? 0,
        ),
        width: (reply['width'] as num?)?.toInt() ?? 0,
        height: (reply['height'] as num?)?.toInt() ?? 0,
        bitrate: (reply['bitrate'] as num?)?.toInt(),
        codec: reply['codec'] as String?,
        hasAudio: reply['hasAudio'] as bool? ?? true,
      );
    } on MissingPluginException {
      throw const VideoFailure(VideoFailureCode.engineMissing);
    } on PlatformException catch (error) {
      throw VideoFailure(switch (error.code) {
        'unsupported' => VideoFailureCode.unsupported,
        'unreadable' => VideoFailureCode.unreadable,
        _ => VideoFailureCode.failed,
      }, detail: error.message);
    }
  }
}
