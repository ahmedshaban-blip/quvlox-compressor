import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:quvlox_compressor/features/image_compress/data/dart_image_compressor.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_source.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_compression_settings.dart';
import 'package:quvlox_compressor/features/image_compress/domain/services/image_size_estimate.dart';

void main() {
  test('a higher quality always estimates more bytes', () {
    int previous = 0;
    for (int quality = 10; quality <= 100; quality += 10) {
      final int bytes = estimateJpegBytes(
        width: 1200,
        height: 900,
        quality: quality,
      );
      expect(bytes, greaterThan(previous));
      previous = bytes;
    }
  });

  test('more pixels estimate more bytes', () {
    final int small = estimateJpegBytes(width: 800, height: 600, quality: 80);
    final int large = estimateJpegBytes(width: 1600, height: 1200, quality: 80);
    expect(large, closeTo(small * 4, small));
  });

  test('the estimate never claims more than the file already weighs', () {
    // A small, already-tight JPEG: the model would predict more than the file.
    expect(
      estimateJpegBytes(
        width: 1400,
        height: 1000,
        quality: 80,
        sourceBytes: 50000,
      ),
      50000,
    );
  });

  test('a file with no pixels estimates nothing', () {
    expect(estimateJpegBytes(width: 0, height: 0, quality: 80), 0);
  });

  test('the estimate lands near what the engine really produces', () async {
    // The same kind of picture the table was measured on: gradients plus
    // noise, which is what makes a photograph expensive to encode.
    final img.Image photo = img.Image(width: 400, height: 300);
    for (int y = 0; y < photo.height; y++) {
      for (int x = 0; x < photo.width; x++) {
        final int base =
            (x * 255 ~/ photo.width + y * 255 ~/ photo.height) ~/ 2;
        final int noise = (x * 31 + y * 17) % 41 - 20;
        photo.setPixelRgb(
          x,
          y,
          (base + noise).clamp(0, 255),
          (base + noise ~/ 2).clamp(0, 255),
          (base - noise).clamp(0, 255),
        );
      }
    }
    final Uint8List raw = Uint8List.fromList(img.encodeJpg(photo, quality: 95));
    const DartImageCompressor engine = DartImageCompressor();

    for (final int quality in <int>[40, 80]) {
      final result = await engine.compress(
        source: CompressionSource(bytes: raw, fileName: 'photo.jpg'),
        settings: ImageCompressionSettings(quality: quality),
      );
      final int estimate = estimateJpegBytes(
        width: 400,
        height: 300,
        quality: quality,
      );
      // The estimate is shown as "about", so a factor of two either way is
      // the contract it promises; anything worse and the label would lie.
      expect(
        estimate,
        inInclusiveRange(result.byteSize ~/ 2, result.byteSize * 2),
        reason:
            'quality $quality: estimated $estimate, real ${result.byteSize}',
      );
    }
  });
}
