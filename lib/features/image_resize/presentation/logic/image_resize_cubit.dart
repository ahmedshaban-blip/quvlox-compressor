import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/resized_image.dart';
import '../../domain/entities/resize_failure.dart';
import '../../domain/entities/resize_options.dart';
import '../../domain/entities/resize_source.dart';
import '../../domain/entities/resize_source_info.dart';
import '../../domain/entities/social_resize_preset.dart';
import '../../domain/services/image_resizer.dart';
import 'image_resize_state.dart';

/// Reads, configures and resizes one image.
class ImageResizeCubit extends Cubit<ImageResizeState> {
  ImageResizeCubit(this._resizer) : super(const ImageResizeIdle());

  final ImageResizer _resizer;

  Future<void> choose(
    ResizeSource source, {
    ResizeOptions? initialOptions,
  }) async {
    if (isClosed) return;
    try {
      final ResizeSourceInfo info = await _resizer.inspect(source.bytes);
      if (isClosed) return;
      emit(
        ImageResizeReady(
          source: source,
          info: info,
          options:
              initialOptions ??
              ResizeOptions(targetWidth: info.width, targetHeight: info.height),
        ),
      );
    } on ResizeFailure catch (failure) {
      if (isClosed) return;
      emit(ImageResizeFailed(source: source, code: failure.code));
    }
  }

  void selectPlatform(SocialResizePlatform platform) {
    final ImageResizeReady? current = _readyState;
    if (current == null) return;
    final List<SocialResizePreset> presets = SocialResizePreset.forPlatform(
      platform,
    );
    if (presets.isEmpty) {
      emit(current.copyWith(platform: platform, clearPreset: true));
      return;
    }
    final SocialResizePreset preset = presets.first;
    emit(
      current.copyWith(
        platform: platform,
        preset: preset,
        options: current.options.copyWith(
          targetWidth: preset.width,
          targetHeight: preset.height,
        ),
      ),
    );
  }

  void selectPreset(SocialResizePreset preset) {
    final ImageResizeReady? current = _readyState;
    if (current == null) return;
    emit(
      current.copyWith(
        platform: preset.platform,
        preset: preset,
        options: current.options.copyWith(
          targetWidth: preset.width,
          targetHeight: preset.height,
        ),
      ),
    );
  }

  void updateOptions(ResizeOptions options) {
    final ImageResizeReady? current = _readyState;
    if (current == null) return;
    final bool dimensionsChanged =
        current.options.targetWidth != options.targetWidth ||
        current.options.targetHeight != options.targetHeight;
    emit(
      current.copyWith(
        options: options,
        platform: dimensionsChanged
            ? SocialResizePlatform.custom
            : current.platform,
        clearPreset: dimensionsChanged,
      ),
    );
  }

  void clampToSource() {
    final ImageResizeReady? current = _readyState;
    if (current == null) return;
    final double scale = <double>[
      1,
      current.info.width / current.options.targetWidth,
      current.info.height / current.options.targetHeight,
    ].reduce((double a, double b) => a < b ? a : b);
    updateOptions(
      current.options.copyWith(
        targetWidth: (current.options.targetWidth * scale)
            .round()
            .clamp(1, current.options.targetWidth)
            .toInt(),
        targetHeight: (current.options.targetHeight * scale)
            .round()
            .clamp(1, current.options.targetHeight)
            .toInt(),
        allowUpscale: false,
      ),
    );
  }

  Future<void> run() async {
    final ImageResizeState current = state;
    if (isClosed || current is! ImageResizeReady) return;
    emit(
      ImageResizeRunning(
        source: current.source,
        info: current.info,
        options: current.options,
      ),
    );
    try {
      final ResizedImage result = await _resizer.resize(
        sourceBytes: current.source.bytes,
        options: current.options,
      );
      if (isClosed) return;
      emit(
        ImageResizeDone(
          source: current.source,
          info: current.info,
          result: result,
          options: current.options,
        ),
      );
    } on ResizeFailure catch (failure) {
      if (isClosed) return;
      emit(
        ImageResizeFailed(
          source: current.source,
          info: current.info,
          code: failure.code,
        ),
      );
    }
  }

  void reset() {
    if (isClosed) return;
    emit(const ImageResizeIdle());
  }

  ImageResizeReady? get _readyState {
    if (isClosed) return null;
    final ImageResizeState current = state;
    return current is ImageResizeReady ? current : null;
  }
}
