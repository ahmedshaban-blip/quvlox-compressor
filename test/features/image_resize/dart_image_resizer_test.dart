import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:quvlox_compressor/features/image_resize/data/dart_image_resizer.dart';
import 'package:quvlox_compressor/features/image_resize/domain/entities/resize_failure.dart';
import 'package:quvlox_compressor/features/image_resize/domain/entities/resize_options.dart';
import 'package:quvlox_compressor/features/image_resize/domain/entities/resized_image.dart';

void main() {
  const DartImageResizer resizer = DartImageResizer();

  Uint8List pngBytes({int width = 8, int height = 4, int? exifOrientation}) {
    final img.Image source = img.Image(width: width, height: height);
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        source.setPixelRgb(x, y, x * 20, y * 40, 100);
      }
    }
    if (exifOrientation != null) {
      source.exif.imageIfd.orientation = exifOrientation;
    }
    return Uint8List.fromList(img.encodePng(source));
  }

  ResizeOptions options({
    int width = 4,
    int height = 4,
    ResizeFitMode fit = ResizeFitMode.crop,
    ResizePadBackground background = ResizePadBackground.white,
    ResizeOutputFormat format = ResizeOutputFormat.png,
    bool allowUpscale = true,
  }) => ResizeOptions(
    targetWidth: width,
    targetHeight: height,
    fitMode: fit,
    padBackground: background,
    outputFormat: format,
    allowUpscale: allowUpscale,
  );

  test('crop encodes exact target pixels without distorting aspect', () async {
    final ResizedImage result = await resizer.resize(
      sourceBytes: pngBytes(),
      options: options(width: 4, height: 4, fit: ResizeFitMode.crop),
    );

    expect(result.width, 4);
    expect(result.height, 4);
    expect(img.decodePng(result.bytes), isNotNull);
  });

  test('pad preserves the whole image and fills the target corners', () async {
    final ResizedImage result = await resizer.resize(
      sourceBytes: pngBytes(width: 4, height: 2),
      options: options(width: 4, height: 4, fit: ResizeFitMode.pad),
    );
    final img.Image decoded = img.decodePng(result.bytes)!;
    final img.Pixel corner = decoded.getPixel(0, 0);

    expect((result.width, result.height), (4, 4));
    expect(
      (corner.r.toInt(), corner.g.toInt(), corner.b.toInt()),
      (255, 255, 255),
    );
    expect(decoded.getPixel(1, 1).b.toInt(), 100);
  });

  test(
    'stretch ignores the source ratio and reaches exact dimensions',
    () async {
      final ResizedImage result = await resizer.resize(
        sourceBytes: pngBytes(width: 8, height: 4),
        options: options(width: 3, height: 7, fit: ResizeFitMode.stretch),
      );

      expect((result.width, result.height), (3, 7));
      expect(img.decodePng(result.bytes), isNotNull);
    },
  );

  test('upscale guard clamps target proportionally when disabled', () async {
    final ResizedImage result = await resizer.resize(
      sourceBytes: pngBytes(width: 8, height: 4),
      options: options(
        width: 16,
        height: 8,
        fit: ResizeFitMode.stretch,
        allowUpscale: false,
      ),
    );

    expect((result.width, result.height), (8, 4));
  });

  test(
    'EXIF orientation is baked before dimensions are read and resized',
    () async {
      final Uint8List source = pngBytes(
        width: 4,
        height: 2,
        exifOrientation: 6,
      );
      final sourceInfo = await resizer.inspect(source);
      final ResizedImage result = await resizer.resize(
        sourceBytes: source,
        options: options(width: 2, height: 4, fit: ResizeFitMode.stretch),
      );

      expect((sourceInfo.width, sourceInfo.height), (2, 4));
      expect((result.originalWidth, result.originalHeight), (2, 4));
      expect((result.width, result.height), (2, 4));
    },
  );

  test(
    'empty, corrupt and oversized sources return stable failure codes',
    () async {
      await expectLater(
        resizer.inspect(Uint8List(0)),
        throwsA(
          isA<ResizeFailure>().having(
            (ResizeFailure failure) => failure.code,
            'code',
            ResizeFailureCode.emptySource,
          ),
        ),
      );
      await expectLater(
        resizer.inspect(Uint8List.fromList(<int>[1, 2, 3, 4])),
        throwsA(
          isA<ResizeFailure>().having(
            (ResizeFailure failure) => failure.code,
            'code',
            ResizeFailureCode.undecodable,
          ),
        ),
      );
      await expectLater(
        resizer.inspect(Uint8List(DartImageResizer.maxSourceBytes + 1)),
        throwsA(
          isA<ResizeFailure>().having(
            (ResizeFailure failure) => failure.code,
            'code',
            ResizeFailureCode.tooLarge,
          ),
        ),
      );
    },
  );

  test(
    'invalid dimensions and unsupported WebP output are typed failures',
    () async {
      await expectLater(
        resizer.resize(sourceBytes: pngBytes(), options: options(width: 0)),
        throwsA(
          isA<ResizeFailure>().having(
            (ResizeFailure failure) => failure.code,
            'code',
            ResizeFailureCode.invalidDimensions,
          ),
        ),
      );
      await expectLater(
        resizer.resize(
          sourceBytes: pngBytes(),
          options: options(format: ResizeOutputFormat.webp),
        ),
        throwsA(
          isA<ResizeFailure>().having(
            (ResizeFailure failure) => failure.code,
            'code',
            ResizeFailureCode.unsupportedFormat,
          ),
        ),
      );
    },
  );
}
