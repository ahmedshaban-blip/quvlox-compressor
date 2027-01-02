import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/video_compression_settings.dart';
import '../../domain/entities/video_info.dart';
import '../../domain/entities/video_source.dart';
import '../../../../core/storage/storage_probe.dart';
import '../../domain/services/video_compressor.dart';
import '../../domain/services/video_probe.dart';
import 'video_compress_state.dart';

/// Probes one video, holds its settings, runs the engine, and can stop it.
class VideoCompressCubit extends Cubit<VideoCompressState>
    with WidgetsBindingObserver {
  VideoCompressCubit({required this.probe, required this.engine})
    : super(const VideoIdle()) {
    // A plain unit test has no binding; the app always does.
    try {
      WidgetsBinding.instance.addObserver(this);
    } on Object {
      // Nothing to observe without a binding.
    }
  }

  /// A phone call, a locked screen or a trip to another app stops the work:
  /// the platform will not keep an encoder running in the background, and a
  /// half-written file is worse than an honest stop. So the run is cancelled
  /// and the screen says why.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.paused) return;
    if (this.state is! VideoRunning) return;
    unawaited(cancel(interrupted: true));
  }

  @override
  Future<void> close() {
    try {
      WidgetsBinding.instance.removeObserver(this);
    } on Object {
      // Nothing was registered.
    }
    return super.close();
  }

  final VideoProbe probe;
  final VideoCompressor engine;

  Future<void> choose(
    VideoSource source, {
    VideoCompressionSettings? initialSettings,
  }) async {
    if (isClosed) return;
    emit(const VideoProbing());
    try {
      final VideoInfo info = await probe.probe(source);
      if (isClosed) return;
      emit(
        VideoReady(
          source: source,
          info: info,
          settings: initialSettings ?? const VideoCompressionSettings(),
        ),
      );
    } on VideoFailure catch (failure) {
      if (isClosed) return;
      emit(VideoFailed(code: failure.code, source: source));
    }
  }

  void updateSettings(VideoCompressionSettings settings) {
    if (isClosed) return;
    final VideoCompressState current = state;
    if (current is! VideoReady) return;
    emit(
      VideoReady(
        source: current.source,
        info: current.info,
        settings: settings,
      ),
    );
  }

  /// Runs the engine. A second call while one is running is ignored.
  /// Roughly what the result will weigh: a compression never writes more than
  /// the source, so the source's own size is the honest ceiling.
  static int roomNeeded(int sourceBytes) => (sourceBytes * 1.2).round();

  /// True between the tap and the engine starting, so a double tap during the
  /// free-space check cannot start two compressions.
  bool _starting = false;

  Future<void> run() async {
    final VideoCompressState current = state;
    if (isClosed || current is! VideoReady || _starting) return;
    _starting = true;

    // Not enough room is checked before anything starts, not discovered when
    // the encoder runs out: a half-written file and a cryptic error is the
    // worst way to learn it.
    // A platform that never answers must not stop the compression: half a
    // second is enough for a disk query, and after that we go ahead and let
    // the engine fail honestly if the disk really is full.
    final int? free = await freeBytes().timeout(
      const Duration(milliseconds: 500),
      onTimeout: () => null,
    );
    _starting = false;
    if (isClosed) return;
    if (free != null && free < roomNeeded(current.source.byteSize)) {
      emit(
        VideoFailed(
          code: VideoFailureCode.notEnoughSpace,
          source: current.source,
        ),
      );
      return;
    }

    emit(
      VideoRunning(
        source: current.source,
        info: current.info,
        settings: current.settings,
        progress: 0,
      ),
    );
    try {
      final result = await engine.compress(
        source: current.source,
        settings: current.settings,
        info: current.info,
        onProgress: (double progress) {
          if (isClosed) return;
          final VideoCompressState now = state;
          if (now is! VideoRunning) return;
          emit(
            VideoRunning(
              source: now.source,
              info: now.info,
              settings: now.settings,
              progress: progress.clamp(0, 1),
            ),
          );
        },
      );
      if (isClosed) return;
      emit(
        VideoDone(source: current.source, info: current.info, result: result),
      );
    } on VideoCompressionCancelled {
      if (isClosed) return;
      emit(
        VideoReady(
          source: current.source,
          info: current.info,
          settings: current.settings,
          interrupted: _interrupted,
        ),
      );
      _interrupted = false;
    } on VideoFailure catch (failure) {
      if (isClosed) return;
      emit(VideoFailed(code: failure.code, source: current.source));
    }
  }

  Future<void> cancel({bool interrupted = false}) async {
    if (state is! VideoRunning) return;
    _interrupted = interrupted;
    await engine.cancel();
  }

  /// Set when the run was stopped by the app losing the foreground, so the
  /// screen can say why instead of silently returning to the controls.
  bool _interrupted = false;

  void reset() {
    if (isClosed) return;
    emit(const VideoIdle());
  }
}
