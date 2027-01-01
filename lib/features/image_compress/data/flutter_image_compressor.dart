import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;

import '../domain/entities/compressed_image.dart';
import '../domain/entities/compression_failure.dart';
import '../domain/entities/compression_source.dart';
import '../domain/entities/image_compression_settings.dart';
import '../domain/entities/image_format.dart';
import '../domain/entities/source_image_info.dart';
import '../domain/services/image_info_reader.dart';
import '../domain/services/target_size.dart';
import '../domain/services/image_compressor.dart';
import 'dart_image_compressor.dart';

/// Compression through the platform's own codec: MediaCodec on Android,
/// ImageIO on iOS, the browser's canvas on the web.
///
/// It is the fast path on a phone. The result is always decoded again to read
/// its real size, so the screen never reports a size the file does not have;
/// and if the engine ignored the cap it was given, the pure-Dart encoder
/// corrects it rather than shipping the wrong dimensions.
/// The size to hand the platform engine as its smallest allowed result: the
/// cap when the user set one, and the picture's own pixels when they did not,
/// never larger than the picture itself.
(int, int) compressionFloor(
  ImageCompressionSettings settings,
  SourceImageInfo info,
) {
  final int? cap = settings.maxDimension;
  if (cap == null) return (info.width, info.height);
  return (
    cap < info.width ? cap : info.width,
    cap < info.height ? cap : info.height,
  );
}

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
    if (source.bytes.length > ImageCompressionSettings.maxSourceBytes) {
      throw const CompressionFailure(CompressionFailureCode.tooLarge);
    }

    // The plugin reads minWidth and minHeight as the size to shrink to, not as
    // a floor: pass 0 and the browser engine builds a 0x0 canvas, pass 1 and it
    // hands back a one-pixel picture that still "succeeds". So the floor is
    // always a real size: the cap when there is one, the file's own pixels when
    // there is not.
    final SourceImageInfo? header = readImageInfo(source.bytes);
    if (header == null) {
      throw const CompressionFailure(CompressionFailureCode.undecodable);
    }
    final (int, int) floor = settings.hasSizeMode
        ? resolveTargetSize(
            settings: settings,
            width: header.width,
            height: header.height,
          )
        : compressionFloor(settings, header);

    final Uint8List raw;
    try {
      raw = await FlutterImageCompress.compressWithList(
        source.bytes,
        minWidth: floor.$1,
        minHeight: floor.$2,
        quality: settings.quality,
        format: switch (resolveOutputFormat(settings.format, header)) {
          ImageFormat.png => CompressFormat.png,
          ImageFormat.webp => CompressFormat.webp,
          ImageFormat.jpeg || ImageFormat.sameAsOriginal => CompressFormat.jpeg,
        },
        keepExif: settings.keepMetadata,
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
