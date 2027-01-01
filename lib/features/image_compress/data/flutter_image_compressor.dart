import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;

import '../domain/entities/compressed_image.dart';
import '../domain/entities/compression_failure.dart';
import '../domain/entities/compression_source.dart';
import '../domain/entities/image_compression_settings.dart';
import '../domain/entities/image_format.dart';
import '../domain/services/image_compressor.dart';
import 'dart_image_compressor.dart';

/// Compression through the platform's own codec: MediaCodec on Android,
/// ImageIO on iOS, the browser's canvas on the web.
///
/// It is the fast path on a phone. The result is always decoded again to read
/// its real size, so the screen never reports a size the file does not have;
/// and if the engine ignored the cap it was given, the pure-Dart encoder
/// corrects it rather than shipping the wrong dimensions.
class FlutterImageCompressor implements ImageCompressor {
  const FlutterImageCompressor();

  @override
  Future<CompressedImage> compress({
    required CompressionSource source,
    required ImageCompressionSettings settings,
  }) async {
    if (source.bytes.isEmpty) {
      throw const CompressionFailure(CompressionFailureCode.emptySource);
    }

    final Uint8List raw;
    try {
      raw = await FlutterImageCompress.compressWithList(
        source.bytes,
        // The plugin reads these as the smallest it may go, so a cap is passed
        // as both. With no cap the smallest allowed size is one pixel, which
        // leaves the image alone; zero is not an option, because the browser
        // engine builds a 0x0 canvas from it and hands back something that is
        // not an image at all.
        minWidth: settings.maxDimension ?? 1,
        minHeight: settings.maxDimension ?? 1,
        quality: settings.quality,
        format: settings.format == ImageFormat.png
            ? CompressFormat.png
            : CompressFormat.jpeg,
        keepExif: false,
      );
    } on Object catch (error) {
      throw CompressionFailure(
        CompressionFailureCode.undecodable,
        detail: '$error',
      );
    }

    final img.Image? decoded = img.decodeImage(raw);
    if (decoded == null) {
      throw const CompressionFailure(CompressionFailureCode.undecodable);
    }

    final int longest = decoded.width >= decoded.height
        ? decoded.width
        : decoded.height;
    final bool tooBig =
        settings.maxDimension != null && longest > settings.maxDimension!;

    final img.Image sized = tooBig
        ? DartImageCompressor.fit(decoded, settings.maxDimension)
        : decoded;
    final Uint8List bytes = tooBig
        ? DartImageCompressor.encode(sized, settings)
        : raw;

    return CompressedImage(
      bytes: bytes,
      width: sized.width,
      height: sized.height,
      format: settings.format,
      originalByteSize: source.byteSize,
    );
  }
}
