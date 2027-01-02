import 'dart:async';

import 'package:quvlox_compressor/features/video_compress/domain/entities/compressed_video.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_compression_settings.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_info.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_source.dart';
import 'package:quvlox_compressor/features/video_compress/domain/services/video_compressor.dart';
import 'package:quvlox_compressor/features/video_compress/domain/services/video_probe.dart';

/// A probe that answers with the info the test gives it.
class FakeVideoProbe implements VideoProbe {
  FakeVideoProbe({required this.info, this.failure, this.responses});

  final VideoInfo info;
  final VideoFailure? failure;
  final List<Object?>? responses;
  int calls = 0;
  VideoSource? lastSource;

  @override
  Future<VideoInfo> probe(VideoSource source) async {
    calls++;
    lastSource = source;
    if (failure != null) throw failure!;
    final List<Object?>? sequence = responses;
    if (sequence != null && calls <= sequence.length) {
      final Object? response = sequence[calls - 1];
      if (response is VideoFailure) throw response;
      if (response is VideoInfo) return response;
      throw StateError('Unexpected fake probe response');
    }
    return info;
  }
}

/// An engine that starts, reports progress, and waits to be finished or
/// cancelled.
class FakeVideoEngine implements VideoCompressor {
  FakeVideoEngine({this.failWith});

  final VideoFailure? failWith;
  bool cancelled = false;
  int started = 0;
  Completer<void>? _gate;
  void Function(double)? _progress;

  @override
  Future<CompressedVideo> compress({
    required VideoSource source,
    required VideoCompressionSettings settings,
    required VideoInfo info,
    required void Function(double progress) onProgress,
  }) async {
    started++;
    _progress = onProgress;
    onProgress(0.25);
    if (failWith != null) throw failWith!;
    _gate = Completer<void>();
    await _gate!.future;
    if (cancelled) throw const VideoCompressionCancelled();
    onProgress(1);
    return const CompressedVideo(
      byteSize: 400000,
      originalByteSize: 1000000,
      width: 480,
      height: 270,
      path: '/tmp/out.mp4',
    );
  }

  void report(double progress) => _progress?.call(progress);

  void finish() => _gate?.complete();

  @override
  Future<void> cancel() async {
    cancelled = true;
    _gate?.complete();
  }
}
