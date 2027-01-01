import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/image_compress/data/flutter_image_compressor.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_compression_settings.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/source_image_info.dart';

/// The platform engine treats the size it is given as what to shrink to, so
/// this number decides what comes out. It is worth its own test: passing 1
/// instead of the picture's own size produced a one-pixel "compressed" image
/// on the web, with a spectacular and completely false saving.
void main() {
  const SourceImageInfo photo = SourceImageInfo(
    width: 1400,
    height: 1000,
    formatName: 'JPG',
  );

  test('with no cap, the floor is the picture itself', () {
    expect(compressionFloor(const ImageCompressionSettings(), photo), (
      1400,
      1000,
    ));
  });

  test('with a cap, the floor is the cap', () {
    expect(
      compressionFloor(
        const ImageCompressionSettings(maxDimension: 720),
        photo,
      ),
      (720, 720),
    );
  });

  test('a cap larger than the picture never asks for an upscale', () {
    expect(
      compressionFloor(
        const ImageCompressionSettings(maxDimension: 2048),
        photo,
      ),
      (1400, 1000),
    );
  });
}
