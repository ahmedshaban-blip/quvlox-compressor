import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/video_compression_settings.dart';
import '../../domain/entities/video_info.dart';
import '../../domain/entities/video_source.dart';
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
  Future<void> run() async {
    final VideoCompressState current = state;
    if (isClosed || current is! VideoReady) return;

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
