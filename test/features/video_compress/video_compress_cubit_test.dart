import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/compressed_video.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_compression_settings.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_info.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_preset.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_source.dart';
import 'package:quvlox_compressor/features/video_compress/domain/services/video_compressor.dart';
import 'package:quvlox_compressor/features/video_compress/domain/services/video_probe.dart';
import 'package:quvlox_compressor/features/video_compress/presentation/logic/video_compress_cubit.dart';
import 'package:quvlox_compressor/features/video_compress/presentation/logic/video_compress_state.dart';

class FakeProbe implements VideoProbe {
  FakeProbe({this.info, this.failure});

  final VideoInfo? info;
  final VideoFailure? failure;

  @override
  Future<VideoInfo> probe(VideoSource source) async {
    if (failure != null) throw failure!;
    return info!;
  }
}

/// An engine the test drives by hand: it reports progress, and can be told to
/// finish or to be cancelled.
class FakeEngine implements VideoCompressor {
  FakeEngine({this.failWith});

  final VideoFailure? failWith;
  int started = 0;
  bool cancelled = false;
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
    onProgress(0.1);
    if (failWith != null) throw failWith!;
    _gate = Completer<void>();
    await _gate!.future;
    if (cancelled) throw const VideoCompressionCancelled();
    onProgress(1);
    return CompressedVideo(
      byteSize: 400,
      originalByteSize: 1000,
      width: 720,
      height: 405,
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

void main() {
  const VideoSource source = VideoSource(
    fileName: 'holiday.mp4',
    path: '/tmp/holiday.mp4',
  );
  const VideoInfo info = VideoInfo(
    duration: Duration(seconds: 30),
    width: 1920,
    height: 1080,
    bitrate: 8000000,
  );

  VideoCompressCubit cubitWith(FakeProbe probe, FakeEngine engine) =>
      VideoCompressCubit(probe: probe, engine: engine);

  test('starts idle', () {
    expect(
      cubitWith(FakeProbe(info: info), FakeEngine()).state,
      isA<VideoIdle>(),
    );
  });

  test(
    'choosing a video probes it and lands ready with the medium preset',
    () async {
      final VideoCompressCubit cubit = cubitWith(
        FakeProbe(info: info),
        FakeEngine(),
      );
      final Future<void> choosing = cubit.choose(source);
      expect(cubit.state, isA<VideoProbing>());
      await choosing;

      final VideoReady ready = cubit.state as VideoReady;
      expect(ready.info, info);
      expect(ready.settings.preset, VideoPreset.medium);
      expect(ready.source, source);
    },
  );

  test('a video that cannot be read fails with a code', () async {
    final VideoCompressCubit cubit = cubitWith(
      FakeProbe(failure: const VideoFailure(VideoFailureCode.unreadable)),
      FakeEngine(),
    );
    await cubit.choose(source);

    final VideoFailed failed = cubit.state as VideoFailed;
    expect(failed.code, VideoFailureCode.unreadable);
    expect(failed.source, source);
  });

  test('settings change only while ready', () async {
    final VideoCompressCubit cubit = cubitWith(
      FakeProbe(info: info),
      FakeEngine(),
    );
    cubit.updateSettings(
      const VideoCompressionSettings(preset: VideoPreset.low),
    );
    expect(cubit.state, isA<VideoIdle>());

    await cubit.choose(source);
    cubit.updateSettings(
      const VideoCompressionSettings(preset: VideoPreset.low),
    );
    expect((cubit.state as VideoReady).settings.preset, VideoPreset.low);
  });

  test('running reports progress and ends done', () async {
    final FakeEngine engine = FakeEngine();
    final VideoCompressCubit cubit = cubitWith(FakeProbe(info: info), engine);
    await cubit.choose(source);

    final Future<void> running = cubit.run();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, isA<VideoRunning>());
    expect((cubit.state as VideoRunning).progress, 0.1);

    engine.report(0.6);
    expect((cubit.state as VideoRunning).progress, 0.6);

    engine.finish();
    await running;

    final VideoDone done = cubit.state as VideoDone;
    expect(done.result.savedFraction, 0.6);
    expect(done.result.width, 720);
  });

  test('cancelling goes back to ready, not to a failure', () async {
    final FakeEngine engine = FakeEngine();
    final VideoCompressCubit cubit = cubitWith(FakeProbe(info: info), engine);
    await cubit.choose(source);

    final Future<void> running = cubit.run();
    await Future<void>.delayed(Duration.zero);
    await cubit.cancel();
    await running;

    expect(engine.cancelled, isTrue);
    expect(cubit.state, isA<VideoReady>());
  });

  test('an engine failure is reported with its code', () async {
    final FakeEngine engine = FakeEngine(
      failWith: const VideoFailure(VideoFailureCode.unsupported),
    );
    final VideoCompressCubit cubit = cubitWith(FakeProbe(info: info), engine);
    await cubit.choose(source);
    await cubit.run();

    final VideoFailed failed = cubit.state as VideoFailed;
    expect(failed.code, VideoFailureCode.unsupported);
  });

  test('a second run while one is in flight is ignored', () async {
    final FakeEngine engine = FakeEngine();
    final VideoCompressCubit cubit = cubitWith(FakeProbe(info: info), engine);
    await cubit.choose(source);

    final Future<void> first = cubit.run();
    await cubit.run();
    expect(engine.started, 1);

    engine.finish();
    await first;
    expect(cubit.state, isA<VideoDone>());
  });

  test('reset goes back to idle, and nothing emits after close', () async {
    final VideoCompressCubit cubit = cubitWith(
      FakeProbe(info: info),
      FakeEngine(),
    );
    await cubit.choose(source);
    cubit.reset();
    expect(cubit.state, isA<VideoIdle>());

    await cubit.choose(source);
    await cubit.close();
    await cubit.choose(source);
    expect(cubit.state, isA<VideoReady>());
  });
}
