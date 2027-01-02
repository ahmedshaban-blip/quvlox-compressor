import 'package:equatable/equatable.dart';

import '../../domain/entities/resized_image.dart';
import '../../domain/entities/resize_failure.dart';
import '../../domain/entities/resize_options.dart';
import '../../domain/entities/resize_source.dart';
import '../../domain/entities/resize_source_info.dart';
import '../../domain/entities/social_resize_preset.dart';

/// Current stage of the image resize flow.
sealed class ImageResizeState extends Equatable {
  const ImageResizeState();
}

final class ImageResizeIdle extends ImageResizeState {
  const ImageResizeIdle();

  @override
  List<Object?> get props => const <Object?>[];
}

final class ImageResizeReady extends ImageResizeState {
  const ImageResizeReady({
    required this.source,
    required this.info,
    required this.options,
    this.platform = SocialResizePlatform.custom,
    this.preset,
  });

  final ResizeSource source;
  final ResizeSourceInfo info;
  final ResizeOptions options;
  final SocialResizePlatform platform;
  final SocialResizePreset? preset;

  bool get hasUpscaleWarning =>
      !options.allowUpscale &&
      (options.targetWidth > info.width || options.targetHeight > info.height);

  ImageResizeReady copyWith({
    ResizeOptions? options,
    SocialResizePlatform? platform,
    SocialResizePreset? preset,
    bool clearPreset = false,
  }) {
    return ImageResizeReady(
      source: source,
      info: info,
      options: options ?? this.options,
      platform: platform ?? this.platform,
      preset: clearPreset ? null : (preset ?? this.preset),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    source,
    info,
    options,
    platform,
    preset,
  ];
}

final class ImageResizeRunning extends ImageResizeState {
  const ImageResizeRunning({
    required this.source,
    required this.info,
    required this.options,
  });

  final ResizeSource source;
  final ResizeSourceInfo info;
  final ResizeOptions options;

  @override
  List<Object?> get props => <Object?>[source, info, options];
}

final class ImageResizeDone extends ImageResizeState {
  const ImageResizeDone({
    required this.source,
    required this.info,
    required this.result,
    required this.options,
  });

  final ResizeSource source;
  final ResizeSourceInfo info;
  final ResizedImage result;
  final ResizeOptions options;

  @override
  List<Object?> get props => <Object?>[source, info, result, options];
}

final class ImageResizeFailed extends ImageResizeState {
  const ImageResizeFailed({
    required this.source,
    required this.code,
    this.info,
  });

  final ResizeSource source;
  final ResizeFailureCode code;
  final ResizeSourceInfo? info;

  @override
  List<Object?> get props => <Object?>[source, code, info];
}
