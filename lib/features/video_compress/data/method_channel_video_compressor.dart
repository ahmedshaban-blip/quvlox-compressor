import 'package:flutter/services.dart';

import '../domain/entities/compressed_video.dart';
import '../domain/entities/video_compression_settings.dart';
import '../domain/entities/video_info.dart';
import '../domain/entities/video_source.dart';
import '../domain/services/video_compressor.dart';

/// Runs the platform's own encoder, over one channel the app owns.
///
/// The platform reports progress by calling back on the same channel, and
/// answers a cancel with the `cancelled` code, which becomes
/// [VideoCompressionCancelled] so the screen can return to its settings
/// instead of showing an error.
class MethodChannelVideoCompressor implements VideoCompressor {
  MethodChannelVideoCompressor();

  static const MethodChannel channel = MethodChannel('quvlox/video');

  void Function(double progress)? _onProgress;

  @override
  Future<CompressedVideo> compress({
    required VideoSource source,
    required VideoCompressionSettings settings,
    required VideoInfo info,
    required void Function(double progress) onProgress,
  }) async {
    final String? path = source.path;
    if (path == null) {
      throw const VideoFailure(VideoFailureCode.engineMissing);
    }

    _onProgress = onProgress;
    channel.setMethodCallHandler(_handlePlatformCall);
    try {
      final Map<String, Object?>? reply = await channel
          .invokeMapMethod<String, Object?>('compress', <String, Object?>{
            'path': path,
            'maxDimension': settings.customMaxDimension,
            'videoBitrate': settings.customVideoBitrate,
            'preset': settings.preset.name,
            'removeAudio': settings.removeAudio,
          });
      if (reply == null) {
        throw const VideoFailure(VideoFailureCode.failed);
      }
      final String? outputPath = reply['path'] as String?;
      final int byteSize = (reply['byteSize'] as num?)?.toInt() ?? 0;
      if (outputPath == null || byteSize <= 0) {
        throw const VideoFailure(VideoFailureCode.failed);
      }
      return CompressedVideo(
        byteSize: byteSize,
        originalByteSize: (reply['originalByteSize'] as num?)?.toInt() ?? 0,
        width: (reply['width'] as num?)?.toInt() ?? info.width,
        height: (reply['height'] as num?)?.toInt() ?? info.height,
        path: outputPath,
      );
    } on MissingPluginException {
      throw const VideoFailure(VideoFailureCode.engineMissing);
    } on PlatformException catch (error) {
      if (error.code == 'cancelled') {
        throw const VideoCompressionCancelled();
      }
      throw VideoFailure(switch (error.code) {
        'unsupported' => VideoFailureCode.unsupported,
        'unreadable' => VideoFailureCode.unreadable,
        'engineMissing' => VideoFailureCode.engineMissing,
        _ => VideoFailureCode.failed,
      }, detail: error.message);
    } finally {
      channel.setMethodCallHandler(null);
      _onProgress = null;
    }
  }

  Future<void> _handlePlatformCall(MethodCall call) async {
    if (call.method != 'progress') return;
    final Object? arguments = call.arguments;
    if (arguments is! Map) return;
    final double? value = (arguments['progress'] as num?)?.toDouble();
    if (value == null) return;
    _onProgress?.call(value.clamp(0, 1));
  }

  @override
  Future<void> cancel() async {
    try {
      await channel.invokeMethod<void>('cancel');
    } on MissingPluginException {
      // Nothing to cancel on a platform without the channel.
    }
  }
}
