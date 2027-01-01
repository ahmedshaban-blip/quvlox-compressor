import 'package:flutter/services.dart';

import '../domain/entities/compressed_video.dart';
import '../domain/entities/video_compression_settings.dart';
import '../domain/entities/video_info.dart';
import '../domain/entities/video_options.dart';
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

    final int? presetCap =
        settings.customMaxDimension ?? settings.preset.maxDimension;
    final int shorter = info.width <= info.height ? info.width : info.height;
    final double scale = presetCap == null || shorter <= presetCap
        ? 1
        : presetCap / shorter;
    final (int, int) base =
        settings.options.resolution == VideoResolution.original
        ? ((info.width * scale).round(), (info.height * scale).round())
        : settings.options.sizeFor(info);
    final (int, int) size = settings.options.shapeOf(base.$1, base.$2);

    _onProgress = onProgress;
    channel.setMethodCallHandler(_handlePlatformCall);
    try {
      final Map<String, Object?>? reply = await channel
          .invokeMapMethod<String, Object?>('compress', <String, Object?>{
            'path': path,
            'maxDimension': settings.customMaxDimension,
            'preset': settings.preset.name,
            'removeAudio':
                settings.removeAudio ||
                settings.options.audio == AudioOption.remove,
            // The rest of the choices, worked out here so every platform gets
            // the same numbers instead of each doing its own arithmetic.
            'width': size.$1,
            'height': size.$2,
            'frameRate': settings.options.frameRate == VideoFrameRate.original
                ? null
                : settings.options.frameRateFor(info),
            'codec': settings.options.codec.name,
            'audioBitrate': settings.options.audioBitrate,
            'videoBitrate':
                settings.options.bitrateFor(info) ??
                settings.customVideoBitrate ??
                settings.preset.targetBitrate(info),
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
