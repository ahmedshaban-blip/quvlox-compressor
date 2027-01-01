import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../domain/entities/compressed_image.dart';
import '../domain/entities/compression_failure.dart';
import '../domain/entities/compression_source.dart';
import '../domain/entities/image_compression_settings.dart';
import '../domain/entities/image_format.dart';
import '../domain/services/image_compressor.dart';
import '../domain/services/target_size.dart';

/// Compression in pure Dart.
///
/// The engine for Windows and any platform without a faster native path, and
/// the one the tests can run here: real bytes in, real bytes out. Its [fit] and
/// [encode] are also the correction a native engine falls back to when it
/// ignores the size it was asked for.
class DartImageCompressor implements ImageCompressor {
  const DartImageCompressor();

  static const int _pngLevel = 6;

  /// The size the settings ask for, applied: a percentage, an exact size, or
  /// a cap on the longest side. A picture already smaller is left alone unless
  /// an exact size was typed.
  static img.Image resizeTo(
    img.Image image,
    ImageCompressionSettings settings,
  ) {
    final (int width, int height) = resolveTargetSize(
      settings: settings,
      width: image.width,
      height: image.height,
    );
    if (width == image.width && height == image.height) return image;
    return img.copyResize(
      image,
      width: width,
      height: height,
      maintainAspect: settings.lockAspect,
      interpolation: img.Interpolation.average,
    );
  }

  /// Caps the longest side, keeping the proportions. A smaller image is left
  /// alone: this never upscales.
  static img.Image fit(img.Image image, int? maxDimension) {
    if (maxDimension == null) return image;
    final int longest = image.width >= image.height
        ? image.width
        : image.height;
    if (longest <= maxDimension) return image;
    return image.width >= image.height
        ? img.copyResize(
            image,
            width: maxDimension,
            interpolation: img.Interpolation.average,
          )
        : img.copyResize(
            image,
            height: maxDimension,
            interpolation: img.Interpolation.average,
          );
  }

  static Uint8List encode(img.Image image, ImageCompressionSettings settings) {
    if (settings.format == ImageFormat.webp ||
        settings.format == ImageFormat.sameAsOriginal) {
      // This engine writes JPEG and PNG only. WebP needs the platform codec,
      // which is where the app sends it; if it ever lands here, it says so.
      throw const CompressionFailure(CompressionFailureCode.unsupportedFormat);
    }
    return switch (settings.format) {
      ImageFormat.jpeg => img.encodeJpg(image, quality: settings.quality),
      ImageFormat.png => img.encodePng(image, level: _pngLevel),
      ImageFormat.webp ||
      ImageFormat.sameAsOriginal => throw const CompressionFailure(
        CompressionFailureCode.unsupportedFormat,
      ),
    };
  }

  @override
  Future<CompressedImage> compress({
    required CompressionSource source,
    required ImageCompressionSettings settings,
  }) async {
    if (source.bytes.isEmpty) {
      throw const CompressionFailure(CompressionFailureCode.emptySource);
    }
    if (source.bytes.length > ImageCompressionSettings.maxSourceBytes) {
      throw const CompressionFailure(CompressionFailureCode.tooLarge);
    }
    final img.Image? decoded = img.decodeImage(source.bytes);
    if (decoded == null) {
      throw const CompressionFailure(CompressionFailureCode.undecodable);
    }

    // Phone photos carry their rotation in EXIF; decoding throws that away,
    // so bake it into the pixels before anything else touches them.
    final img.Image oriented = img.bakeOrientation(decoded);
    final img.Image sized = resizeTo(oriented, settings);
    final Uint8List out = encode(sized, settings);

    return CompressedImage(
      bytes: out,
      width: sized.width,
      height: sized.height,
      format: settings.format,
      originalByteSize: source.byteSize,
    );
  }
}
