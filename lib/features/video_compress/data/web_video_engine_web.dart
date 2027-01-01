import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import '../domain/entities/compressed_video.dart';
import '../domain/entities/video_compression_settings.dart';
import '../domain/entities/video_info.dart';
import '../domain/entities/video_options.dart';
import '../domain/entities/video_source.dart';
import '../domain/services/video_compressor.dart';
import '../domain/services/video_probe.dart';

/// The browser's video engine.
///
/// A tab has no file system and no encoder API worth trusting across browsers,
/// so this plays the file through a canvas at the target size and records that
/// canvas with MediaRecorder. It is the one route that needs no third-party
/// muxer and works the same in Chrome and Safari; the price is that it runs at
/// playback speed, which the screen says.
class WebVideoEngine implements VideoProbe, VideoCompressor {
  web.HTMLVideoElement? _video;
  web.MediaRecorder? _recorder;
  bool _cancelled = false;

  static const List<String> _preferredTypes = <String>[
    'video/mp4;codecs=avc1.42001f',
    'video/mp4',
    'video/webm;codecs=vp8',
    'video/webm',
  ];

  String? get _mimeType {
    for (final String type in _preferredTypes) {
      if (web.MediaRecorder.isTypeSupported(type)) return type;
    }
    return null;
  }

  Future<web.HTMLVideoElement> _load(VideoSource source) async {
    final Uint8List? bytes = source.bytes;
    if (bytes == null) {
      throw const VideoFailure(VideoFailureCode.unreadable);
    }
    final web.Blob blob = web.Blob(
      <JSAny>[bytes.toJS].toJS,
      web.BlobPropertyBag(type: 'video/mp4'),
    );
    final String url = web.URL.createObjectURL(blob);
    final web.HTMLVideoElement video = web.HTMLVideoElement()
      ..src = url
      ..muted = true
      ..playsInline = true
      ..crossOrigin = 'anonymous';

    final Completer<void> ready = Completer<void>();
    video.addEventListener(
      'loadedmetadata',
      ((web.Event _) {
        if (!ready.isCompleted) ready.complete();
      }).toJS,
    );
    video.addEventListener(
      'error',
      ((web.Event _) {
        if (!ready.isCompleted) {
          ready.completeError(const VideoFailure(VideoFailureCode.unreadable));
        }
      }).toJS,
    );
    video.load();

    try {
      await ready.future.timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const VideoFailure(VideoFailureCode.unreadable);
    }
    if (video.videoWidth <= 0 || video.videoHeight <= 0) {
      throw const VideoFailure(VideoFailureCode.unsupported);
    }
    _video = video;
    return video;
  }

  @override
  Future<VideoInfo> probe(VideoSource source) async {
    final web.HTMLVideoElement video = await _load(source);
    final double seconds = video.duration;
    return VideoInfo(
      duration: Duration(
        milliseconds: seconds.isFinite ? (seconds * 1000).round() : 0,
      ),
      width: video.videoWidth,
      height: video.videoHeight,
      hasAudio: true,
    );
  }

  @override
  Future<CompressedVideo> compress({
    required VideoSource source,
    required VideoCompressionSettings settings,
    required VideoInfo info,
    required void Function(double progress) onProgress,
  }) async {
    final String? mimeType = _mimeType;
    if (mimeType == null) {
      throw const VideoFailure(VideoFailureCode.unsupported);
    }
    final web.HTMLVideoElement video = await _load(source);
    _cancelled = false;

    // The same arithmetic every other engine gets: the preset caps the shorter
    // side, the size list and the shape are applied on top, and both numbers
    // come out even.
    final VideoOptions options = settings.options;
    final int? presetCap =
        settings.customMaxDimension ?? settings.preset.maxDimension;
    final (int, int) base;
    if (options.resolution == VideoResolution.original && presetCap != null) {
      final int shorter = info.width <= info.height ? info.width : info.height;
      final double scale = shorter > presetCap ? presetCap / shorter : 1;
      base = ((info.width * scale).round(), (info.height * scale).round());
    } else {
      base = options.sizeFor(info);
    }
    final (int width, int height) = options.shapeOf(base.$1, base.$2);
    final bool cropping =
        options.aspectRatio != VideoAspectRatio.original &&
        options.aspectMode == AspectMode.crop;
    final int frames = options.frameRate == VideoFrameRate.original
        ? 30
        : options.frameRateFor(info);

    final web.HTMLCanvasElement canvas = web.HTMLCanvasElement()
      ..width = width
      ..height = height;
    final web.CanvasRenderingContext2D context =
        canvas.getContext('2d')! as web.CanvasRenderingContext2D;
    final web.MediaStream stream = canvas.captureStream(frames);

    // The canvas carries no sound, so the video's own audio track is added to
    // the recorded stream. Dropping it silently would be a different file than
    // the one the user asked for.
    if (!settings.removeAudio && options.audio != AudioOption.remove) {
      final web.MediaStream videoStream = video.captureStream();
      final JSArray<web.MediaStreamTrack> audio = videoStream.getAudioTracks();
      for (int i = 0; i < audio.length; i++) {
        stream.addTrack(audio[i]);
      }
    }

    final int bitrate =
        options.bitrateFor(info) ??
        settings.customVideoBitrate ??
        settings.preset.targetBitrate(info);
    final web.MediaRecorder recorder = web.MediaRecorder(
      stream,
      web.MediaRecorderOptions(mimeType: mimeType, videoBitsPerSecond: bitrate),
    );
    _recorder = recorder;

    final List<web.Blob> chunks = <web.Blob>[];
    final Completer<void> stopped = Completer<void>();
    recorder.ondataavailable = ((web.BlobEvent event) {
      if (event.data.size > 0) chunks.add(event.data);
    }).toJS;
    recorder.onstop = ((web.Event _) {
      if (!stopped.isCompleted) stopped.complete();
    }).toJS;

    final Completer<void> played = Completer<void>();
    video.addEventListener(
      'ended',
      ((web.Event _) {
        if (!played.isCompleted) played.complete();
      }).toJS,
    );

    recorder.start(1000);
    await video.play().toDart;

    final Timer ticker = Timer.periodic(const Duration(milliseconds: 33), (
      Timer _,
    ) {
      if (video.readyState >= 2) {
        if (cropping) {
          // Fill the frame and cut the overflow: the picture is never squashed.
          final double sourceAspect = video.videoWidth / video.videoHeight;
          final double targetAspect = width / height;
          double sx = 0;
          double sy = 0;
          double sw = video.videoWidth.toDouble();
          double sh = video.videoHeight.toDouble();
          if (sourceAspect > targetAspect) {
            sw = sh * targetAspect;
            sx = (video.videoWidth - sw) / 2;
          } else {
            sh = sw / targetAspect;
            sy = (video.videoHeight - sh) / 2;
          }
          context.drawImage(
            video,
            sx,
            sy,
            sw,
            sh,
            0,
            0,
            width.toDouble(),
            height.toDouble(),
          );
        } else if (options.aspectRatio != VideoAspectRatio.original) {
          // Pad: keep the whole picture, centred, and fill the rest with black.
          final double sourceAspect = video.videoWidth / video.videoHeight;
          final double targetAspect = width / height;
          double drawWidth = width.toDouble();
          double drawHeight = height.toDouble();
          if (sourceAspect > targetAspect) {
            drawHeight = width / sourceAspect;
          } else {
            drawWidth = height * sourceAspect;
          }
          context
            ..fillStyle = '#000000'.toJS
            ..fillRect(0, 0, width.toDouble(), height.toDouble())
            ..drawImage(
              video,
              (width - drawWidth) / 2,
              (height - drawHeight) / 2,
              drawWidth,
              drawHeight,
            );
        } else {
          context.drawImage(video, 0, 0, width.toDouble(), height.toDouble());
        }
      }
      final double total = video.duration;
      if (total > 0 && total.isFinite) {
        onProgress((video.currentTime / total).clamp(0.0, 0.99));
      }
    });

    await played.future.timeout(const Duration(minutes: 10));
    ticker.cancel();
    recorder.stop();
    await stopped.future.timeout(const Duration(seconds: 20));

    if (_cancelled) {
      throw const VideoCompressionCancelled();
    }

    final web.Blob output = web.Blob(
      chunks.toJS,
      web.BlobPropertyBag(type: mimeType),
    );
    final JSArrayBuffer buffer = await output.arrayBuffer().toDart;
    final Uint8List bytes = buffer.toDart.asUint8List();
    onProgress(1);
    web.URL.revokeObjectURL(video.src);

    return CompressedVideo(
      byteSize: bytes.length,
      originalByteSize: source.byteSize,
      width: width,
      height: height,
      bytes: bytes,
    );
  }

  @override
  Future<void> cancel() async {
    _cancelled = true;
    _video?.pause();
    _recorder?.stop();
  }
}
