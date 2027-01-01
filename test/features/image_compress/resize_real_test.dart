import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:quvlox_compressor/features/image_compress/data/dart_image_compressor.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_source.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_compression_settings.dart';

/// Real encodes, not just the maths: the size the screen asks for is the size
/// that comes out of the pixels.
void main() {
  final img.Image picture = img.Image(width: 1600, height: 1200);
  for (int y = 0; y < picture.height; y++) {
    for (int x = 0; x < picture.width; x++) {
      picture.setPixelRgb(x, y, x % 255, y % 255, (x + y) % 255);
    }
  }
  final Uint8List raw = Uint8List.fromList(img.encodeJpg(picture, quality: 92));
  const DartImageCompressor engine = DartImageCompressor();

  Future<(int, int)> sizeWith(ImageCompressionSettings settings) async {
    final result = await engine.compress(
      source: CompressionSource(bytes: raw, fileName: 'photo.jpg'),
      settings: settings,
    );
    return (result.width, result.height);
  }

  test('half size comes out at half size', () async {
    expect(await sizeWith(const ImageCompressionSettings(percent: 50)), (
      800,
      600,
    ));
  });

  test('a quarter comes out at a quarter', () async {
    expect(await sizeWith(const ImageCompressionSettings(percent: 25)), (
      400,
      300,
    ));
  });

  test('a custom width keeps the shape', () async {
    expect(await sizeWith(const ImageCompressionSettings(customWidth: 900)), (
      900,
      675,
    ));
  });

  test('a custom width and height with the lock off is exactly that', () async {
    expect(
      await sizeWith(
        const ImageCompressionSettings(
          customWidth: 800,
          customHeight: 800,
          lockAspect: false,
        ),
      ),
      (800, 800),
    );
  });
}
