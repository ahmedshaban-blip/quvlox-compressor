import 'package:equatable/equatable.dart';

/// How the source pixels fit the requested output dimensions.
enum ResizeFitMode { crop, pad, stretch }

/// Solid or transparent canvas for [ResizeFitMode.pad].
enum ResizePadBackground { white, black, transparent }

/// Encoded file format for the resized result.
enum ResizeOutputFormat { jpeg, png, webp, sameAsOriginal }

/// User choices for one resize operation.
class ResizeOptions extends Equatable {
  const ResizeOptions({
    required this.targetWidth,
    required this.targetHeight,
    this.fitMode = ResizeFitMode.crop,
    this.focalX = 0.5,
    this.focalY = 0.5,
    this.padBackground = ResizePadBackground.white,
    this.outputFormat = ResizeOutputFormat.sameAsOriginal,
    this.quality = 85,
    this.allowUpscale = false,
    this.keepMetadata = false,
    this.lockAspect = true,
  });

  final int targetWidth;
  final int targetHeight;
  final ResizeFitMode fitMode;
  final double focalX;
  final double focalY;
  final ResizePadBackground padBackground;
  final ResizeOutputFormat outputFormat;
  final int quality;
  final bool allowUpscale;
  final bool keepMetadata;
  final bool lockAspect;

  ResizeOptions copyWith({
    int? targetWidth,
    int? targetHeight,
    ResizeFitMode? fitMode,
    double? focalX,
    double? focalY,
    ResizePadBackground? padBackground,
    ResizeOutputFormat? outputFormat,
    int? quality,
    bool? allowUpscale,
    bool? keepMetadata,
    bool? lockAspect,
  }) {
    return ResizeOptions(
      targetWidth: targetWidth ?? this.targetWidth,
      targetHeight: targetHeight ?? this.targetHeight,
      fitMode: fitMode ?? this.fitMode,
      focalX: focalX ?? this.focalX,
      focalY: focalY ?? this.focalY,
      padBackground: padBackground ?? this.padBackground,
      outputFormat: outputFormat ?? this.outputFormat,
      quality: quality ?? this.quality,
      allowUpscale: allowUpscale ?? this.allowUpscale,
      keepMetadata: keepMetadata ?? this.keepMetadata,
      lockAspect: lockAspect ?? this.lockAspect,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    targetWidth,
    targetHeight,
    fitMode,
    focalX,
    focalY,
    padBackground,
    outputFormat,
    quality,
    allowUpscale,
    keepMetadata,
    lockAspect,
  ];
}
