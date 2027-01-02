import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/compression_failure.dart';
import '../../domain/entities/compression_source.dart';
import '../../domain/entities/image_compression_settings.dart';
import '../../domain/services/image_info_reader.dart';
import '../../domain/services/image_compressor.dart';
import 'image_compress_state.dart';

/// Runs one image through the engine, and holds the settings it ran with.
///
/// The cubit knows nothing about which engine it got: the contract is the
/// only thing it touches.
class ImageCompressCubit extends Cubit<ImageCompressState> {
  ImageCompressCubit(this._compressor) : super(const ImageCompressIdle());

  final ImageCompressor _compressor;

  void choose(
    CompressionSource source, {
    ImageCompressionSettings? initialSettings,
  }) {
    if (isClosed) return;
    emit(
      ImageCompressReady(
        source: source,
        settings: initialSettings ?? const ImageCompressionSettings(),
        // Read from the header, so the screen can say what the file is before
        // anything runs.
        info: readImageInfo(source.bytes),
      ),
    );
  }

  void updateSettings(ImageCompressionSettings settings) {
    if (isClosed) return;
    final ImageCompressState current = state;
    if (current is! ImageCompressReady) return;
    emit(
      ImageCompressReady(
        source: current.source,
        settings: settings,
        info: current.info,
      ),
    );
  }

  /// Runs the engine. A second call while one is running is ignored, so a
  /// double tap cannot start two compressions of the same file.
  Future<void> run() async {
    final ImageCompressState current = state;
    if (isClosed || current is! ImageCompressReady) return;

    emit(
      ImageCompressRunning(source: current.source, settings: current.settings),
    );
    try {
      final result = await _compressor.compress(
        source: current.source,
        settings: current.settings,
      );
      if (isClosed) return;
      emit(ImageCompressDone(source: current.source, result: result));
    } on CompressionFailure catch (failure) {
      if (isClosed) return;
      emit(ImageCompressFailed(source: current.source, code: failure.code));
    }
  }

  void reset() {
    if (isClosed) return;
    emit(const ImageCompressIdle());
  }
}
