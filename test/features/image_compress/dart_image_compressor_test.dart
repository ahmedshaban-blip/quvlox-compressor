import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:quvlox_compressor/features/image_compress/data/dart_image_compressor.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compressed_image.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_failure.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_source.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_compression_settings.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_format.dart';

/// Real bytes in, real bytes out: these tests build an actual photograph-like
/// image, compress it, and decode the result. A green run here means the
/// compressor does its job, not that the wiring compiles.
void main() {
  const DartImageCompressor compressor = DartImageCompressor();

  Uint8List photoBytes({
    int width = 1600,
    int height = 1200,
    int exifOrientation = 1,
  }) {
    final img.Image picture = img.Image(width: width, height: height);
    int seed = 12345;
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        seed = (seed * 1103515245 + 12345) & 0x7fffffff;
        final int noise = (seed >> 16) % 40;
        picture.setPixelRgb(
          x,
          y,
          (x * 255 ~/ width + noise) % 256,
          (y * 255 ~/ height + noise) % 256,
          ((x + y) * 255 ~/ (width + height)) % 256,
        );
      }
    }
    picture.exif.imageIfd.orientation = exifOrientation;
    return Uint8List.fromList(img.encodePng(picture));
  }

  test('a 1600x1200 photo becomes a smaller 800px JPEG', () async {
    final Uint8List original = photoBytes();
    final CompressedImage result = await compressor.compress(
      source: CompressionSource(bytes: original, fileName: 'holiday.png'),
      settings: const ImageCompressionSettings(quality: 70, maxDimension: 800),
    );

    expect(result.width, 800);
    expect(result.height, 600);
    expect(result.format, ImageFormat.jpeg);
    expect(result.byteSize, lessThan(original.length));
    expect(result.originalByteSize, original.length);
    expect(result.savedBytes, greaterThan(0));
    expect(img.decodeJpg(result.bytes), isNotNull);
  });

  test('a portrait photo keeps its proportions when capped', () async {
    final CompressedImage result = await compressor.compress(
      source: CompressionSource(
        bytes: photoBytes(width: 900, height: 1600),
        fileName: 'portrait.png',
      ),
      settings: const ImageCompressionSettings(maxDimension: 400),
    );

    expect(result.height, 400);
    expect(result.width, 225);
  });

  test('no cap keeps the original pixel size', () async {
    final CompressedImage result = await compressor.compress(
      source: CompressionSource(bytes: photoBytes(), fileName: 'full.png'),
      settings: const ImageCompressionSettings(quality: 60),
    );

    expect(result.width, 1600);
    expect(result.height, 1200);
  });

  test('a smaller quality setting produces fewer bytes', () async {
    final Uint8List original = photoBytes();
    final CompressionSource source = CompressionSource(
      bytes: original,
      fileName: 'q.png',
    );

    final CompressedImage high = await compressor.compress(
      source: source,
      settings: const ImageCompressionSettings(quality: 90),
    );
    final CompressedImage low = await compressor.compress(
      source: source,
      settings: const ImageCompressionSettings(quality: 30),
    );

    expect(low.byteSize, lessThan(high.byteSize));
  });

  test('PNG comes out as a real PNG', () async {
    final CompressedImage result = await compressor.compress(
      source: CompressionSource(bytes: photoBytes(), fileName: 'x.png'),
      settings: const ImageCompressionSettings(format: ImageFormat.png),
    );

    expect(result.format, ImageFormat.png);
    expect(img.decodePng(result.bytes), isNotNull);
  });

  test('a photo with EXIF rotation is baked the right way up', () async {
    // Orientation 6 means the camera was turned: the stored pixels are
    // landscape, the picture is portrait.
    final CompressedImage result = await compressor.compress(
      source: CompressionSource(
        bytes: photoBytes(width: 1600, height: 1200, exifOrientation: 6),
        fileName: 'turned.jpg',
      ),
      settings: const ImageCompressionSettings(maxDimension: 800),
    );

    expect(result.width, 600);
    expect(result.height, 800);
  });

  test('bytes that are not an image fail with a code, not a crash', () async {
    await expectLater(
      compressor.compress(
        source: CompressionSource(
          bytes: Uint8List.fromList(<int>[1, 2, 3, 4]),
          fileName: 'broken.jpg',
        ),
        settings: const ImageCompressionSettings(),
      ),
      throwsA(
        isA<CompressionFailure>().having(
          (CompressionFailure f) => f.code,
          'code',
          CompressionFailureCode.undecodable,
        ),
      ),
    );
  });

  test('an empty file fails with its own code', () async {
    await expectLater(
      compressor.compress(
        source: CompressionSource(bytes: Uint8List(0), fileName: 'empty.jpg'),
        settings: const ImageCompressionSettings(),
      ),
      throwsA(
        isA<CompressionFailure>().having(
          (CompressionFailure f) => f.code,
          'code',
          CompressionFailureCode.emptySource,
        ),
      ),
    );
  });

  test('savedFraction says how much of the file is gone', () {
    final CompressedImage result = CompressedImage(
      bytes: _placeholderBytes,
      width: 1,
      height: 1,
      format: ImageFormat.jpeg,
      originalByteSize: 1000,
    );

    expect(result.byteSize, 250);
    expect(result.savedFraction, 0.75);
  });
}

final Uint8List _placeholderBytes = Uint8List(250);
