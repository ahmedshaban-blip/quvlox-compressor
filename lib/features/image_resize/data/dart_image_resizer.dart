import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../domain/entities/resized_image.dart';
import '../domain/entities/resize_failure.dart';
import '../domain/entities/resize_options.dart';
import '../domain/entities/resize_source_info.dart';
import '../domain/services/image_resizer.dart';

/// Offline image resizing backed by the pure-Dart `image` package.
class DartImageResizer implements ImageResizer {
  const DartImageResizer();

  static const int maxSourceBytes = 200 * 1024 * 1024;
  static const int _pngLevel = 6;

  @override
  Future<ResizeSourceInfo> inspect(Uint8List sourceBytes) async {
    final img.Image source = _decode(sourceBytes);
    return ResizeSourceInfo(
      width: source.width,
      height: source.height,
      format: _sourceFormat(sourceBytes),
      byteSize: sourceBytes.length,
    );
  }

  static img.Image _decode(Uint8List sourceBytes) {
    if (sourceBytes.isEmpty) {
      throw const ResizeFailure(ResizeFailureCode.emptySource);
    }
    if (sourceBytes.length > maxSourceBytes) {
      throw const ResizeFailure(ResizeFailureCode.tooLarge);
    }
    try {
      final img.Image? image = img.decodeImage(sourceBytes);
      if (image == null) {
        throw const ResizeFailure(ResizeFailureCode.undecodable);
      }
      return img.bakeOrientation(image);
    } on ResizeFailure {
      rethrow;
    } on Object {
      throw const ResizeFailure(ResizeFailureCode.undecodable);
    }
  }

  @override
  Future<ResizedImage> resize({
    required Uint8List sourceBytes,
    required ResizeOptions options,
  }) async {
    if (sourceBytes.isEmpty) {
      throw const ResizeFailure(ResizeFailureCode.emptySource);
    }
    if (sourceBytes.length > maxSourceBytes) {
      throw const ResizeFailure(ResizeFailureCode.tooLarge);
    }
    if (options.targetWidth < 1 || options.targetHeight < 1) {
      throw const ResizeFailure(ResizeFailureCode.invalidDimensions);
    }

    final img.Image decoded = _decode(sourceBytes);

    final int originalWidth = decoded.width;
    final int originalHeight = decoded.height;
    final ResizeOutputFormat format = _resolveFormat(
      options.outputFormat,
      _sourceFormat(sourceBytes),
    );
    final (int width, int height) = _outputDimensions(decoded, options);
    final img.Image output = _fit(
      decoded,
      width: width,
      height: height,
      options: options,
      format: format,
    );
    _copyOrStripMetadata(decoded, output, options.keepMetadata);

    final Uint8List bytes = switch (format) {
      ResizeOutputFormat.jpeg => img.encodeJpg(
        output,
        quality: options.quality.clamp(1, 100).toInt(),
      ),
      ResizeOutputFormat.png => img.encodePng(output, level: _pngLevel),
      ResizeOutputFormat.webp || ResizeOutputFormat.sameAsOriginal =>
        throw const ResizeFailure(ResizeFailureCode.unsupportedFormat),
    };

    return ResizedImage(
      bytes: bytes,
      width: output.width,
      height: output.height,
      originalWidth: originalWidth,
      originalHeight: originalHeight,
      originalByteSize: sourceBytes.length,
      format: format,
    );
  }

  static (int, int) _outputDimensions(img.Image source, ResizeOptions options) {
    if (options.allowUpscale) {
      return (options.targetWidth, options.targetHeight);
    }
    final double scale = <double>[
      1,
      source.width / options.targetWidth,
      source.height / options.targetHeight,
    ].reduce((double a, double b) => a < b ? a : b);
    return (
      (options.targetWidth * scale)
          .round()
          .clamp(1, options.targetWidth)
          .toInt(),
      (options.targetHeight * scale)
          .round()
          .clamp(1, options.targetHeight)
          .toInt(),
    );
  }

  static img.Image _fit(
    img.Image source, {
    required int width,
    required int height,
    required ResizeOptions options,
    required ResizeOutputFormat format,
  }) {
    return switch (options.fitMode) {
      ResizeFitMode.crop => _crop(
        source,
        width: width,
        height: height,
        focalX: options.focalX,
        focalY: options.focalY,
      ),
      ResizeFitMode.pad => _pad(
        source,
        width: width,
        height: height,
        background: options.padBackground,
        format: format,
      ),
      ResizeFitMode.stretch => img.copyResize(
        source,
        width: width,
        height: height,
        maintainAspect: false,
        interpolation: img.Interpolation.average,
      ),
    };
  }

  static img.Image _crop(
    img.Image source, {
    required int width,
    required int height,
    required double focalX,
    required double focalY,
  }) {
    final double targetRatio = width / height;
    final double sourceRatio = source.width / source.height;
    final int cropWidth = sourceRatio > targetRatio
        ? (source.height * targetRatio).round().clamp(1, source.width).toInt()
        : source.width;
    final int cropHeight = sourceRatio > targetRatio
        ? source.height
        : (source.width / targetRatio).round().clamp(1, source.height).toInt();
    final double xFraction = focalX.clamp(0, 1).toDouble();
    final double yFraction = focalY.clamp(0, 1).toDouble();
    final int left = ((source.width - cropWidth) * xFraction).round();
    final int top = ((source.height - cropHeight) * yFraction).round();
    final img.Image cropped = img.copyCrop(
      source,
      x: left,
      y: top,
      width: cropWidth,
      height: cropHeight,
    );
    return img.copyResize(
      cropped,
      width: width,
      height: height,
      interpolation: img.Interpolation.average,
    );
  }

  static img.Image _pad(
    img.Image source, {
    required int width,
    required int height,
    required ResizePadBackground background,
    required ResizeOutputFormat format,
  }) {
    if (background == ResizePadBackground.transparent &&
        format == ResizeOutputFormat.jpeg) {
      throw const ResizeFailure(ResizeFailureCode.unsupportedFormat);
    }
    final double scale = <double>[
      width / source.width,
      height / source.height,
    ].reduce((double a, double b) => a < b ? a : b);
    final int fittedWidth = (source.width * scale)
        .round()
        .clamp(1, width)
        .toInt();
    final int fittedHeight = (source.height * scale)
        .round()
        .clamp(1, height)
        .toInt();
    final img.Image resized = img.copyResize(
      source,
      width: fittedWidth,
      height: fittedHeight,
      interpolation: img.Interpolation.average,
    );
    final img.Image canvas = img.Image(
      width: width,
      height: height,
      numChannels: 4,
    );
    final img.ColorRgba8 color = switch (background) {
      ResizePadBackground.white => img.ColorRgba8(255, 255, 255, 255),
      ResizePadBackground.black => img.ColorRgba8(0, 0, 0, 255),
      ResizePadBackground.transparent => img.ColorRgba8(0, 0, 0, 0),
    };
    img.fill(canvas, color: color);
    img.compositeImage(
      canvas,
      resized,
      dstX: (width - fittedWidth) ~/ 2,
      dstY: (height - fittedHeight) ~/ 2,
    );
    return canvas;
  }

  static ResizeOutputFormat _resolveFormat(
    ResizeOutputFormat requested,
    ResizeOutputFormat detected,
  ) {
    final ResizeOutputFormat selected =
        requested == ResizeOutputFormat.sameAsOriginal ? detected : requested;
    if (selected == ResizeOutputFormat.webp ||
        selected == ResizeOutputFormat.sameAsOriginal) {
      throw const ResizeFailure(ResizeFailureCode.unsupportedFormat);
    }
    return selected;
  }

  static ResizeOutputFormat _sourceFormat(Uint8List bytes) {
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return ResizeOutputFormat.webp;
    }
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4e &&
        bytes[3] == 0x47) {
      return ResizeOutputFormat.png;
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xff &&
        bytes[1] == 0xd8 &&
        bytes[2] == 0xff) {
      return ResizeOutputFormat.jpeg;
    }
    return ResizeOutputFormat.sameAsOriginal;
  }

  static void _copyOrStripMetadata(
    img.Image source,
    img.Image output,
    bool keepMetadata,
  ) {
    output.exif = keepMetadata
        ? img.ExifData.from(source.exif)
        : img.ExifData();
    if (keepMetadata) {
      output.iccProfile = source.iccProfile;
    } else {
      output.iccProfile = null;
    }
  }
}
