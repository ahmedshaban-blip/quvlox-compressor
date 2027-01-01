import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/video_compression_settings.dart';
import '../../domain/entities/video_info.dart';
import '../../domain/entities/video_source.dart';
import '../../../../core/storage/storage_probe.dart';
import '../../domain/services/video_compressor.dart';
import '../../domain/services/video_probe.dart';
import 'video_compress_state.dart';

/// Probes one video, holds its settings, runs the engine, and can stop it.
class VideoCompressCubit extends Cubit<VideoCompressState> {
  VideoCompressCubit({required this.probe, required this.engine})
    : super(const VideoIdle());

  final VideoProbe probe;
  final VideoCompressor engine;

  Future<void> choose(VideoSource source) async {
    if (isClosed) return;
    emit(const VideoProbing());
    try {
      final VideoInfo info = await probe.probe(source);
      if (isClosed) return;
      emit(
        VideoReady(
          source: source,
          info: info,
          settings: const VideoCompressionSettings(),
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
        ),
      );
    } on VideoFailure catch (failure) {
      if (isClosed) return;
      emit(VideoFailed(code: failure.code, source: current.source));
    }
  }

  Future<void> cancel() async {
    if (state is! VideoRunning) return;
    await engine.cancel();
  }

  void reset() {
    if (isClosed) return;
    emit(const VideoIdle());
  }
}
