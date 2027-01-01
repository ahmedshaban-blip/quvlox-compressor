import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_compression_settings.dart';
import 'package:quvlox_compressor/features/image_compress/domain/services/target_size.dart';

void main() {
  (int, int) sizeFor(ImageCompressionSettings settings) =>
      resolveTargetSize(settings: settings, width: 1600, height: 1200);

  test('nothing chosen keeps the picture as it is', () {
    expect(sizeFor(const ImageCompressionSettings()), (1600, 1200));
  });

  test('a cap still works', () {
    expect(sizeFor(const ImageCompressionSettings(maxDimension: 800)), (
      800,
      600,
    ));
  });

  test('a percentage shrinks both sides', () {
    expect(sizeFor(const ImageCompressionSettings(percent: 50)), (800, 600));
    expect(sizeFor(const ImageCompressionSettings(percent: 25)), (400, 300));
    expect(sizeFor(const ImageCompressionSettings(percent: 75)), (1200, 900));
  });

  test('a custom width with the aspect locked follows the shape', () {
    expect(
      sizeFor(
        const ImageCompressionSettings(customWidth: 800, lockAspect: true),
      ),
      (800, 600),
    );
  });

  test('a custom height with the aspect locked follows the shape too', () {
    expect(
      sizeFor(
        const ImageCompressionSettings(customHeight: 300, lockAspect: true),
      ),
      (400, 300),
    );
  });

  test('with the lock off, both numbers are used as typed', () {
    expect(
      sizeFor(
        const ImageCompressionSettings(
          customWidth: 800,
          customHeight: 800,
          lockAspect: false,
        ),
      ),
      (800, 800),
    );
  });

  test('an exact size is honoured even when it is larger than the picture', () {
    expect(
      sizeFor(
        const ImageCompressionSettings(customWidth: 3200, lockAspect: true),
      ),
      (3200, 2400),
    );
  });

  test('a size never comes back as zero', () {
    expect(
      sizeFor(
        const ImageCompressionSettings(
          customWidth: 1,
          customHeight: 1,
          lockAspect: false,
        ),
      ),
      (1, 1),
    );
  });
}
