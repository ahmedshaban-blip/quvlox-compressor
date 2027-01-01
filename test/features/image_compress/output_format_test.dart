import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:quvlox_compressor/features/image_compress/data/dart_image_compressor.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_failure.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_source.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_compression_settings.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_format.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/source_image_info.dart';
import 'package:quvlox_compressor/features/image_compress/domain/services/target_size.dart';

void main() {
  group('same as the original', () {
    test('a PNG stays a PNG', () {
      expect(
        resolveOutputFormat(
          ImageFormat.sameAsOriginal,
          const SourceImageInfo(width: 1, height: 1, formatName: 'PNG'),
        ),
        ImageFormat.png,
      );
    });

    test('a JPG stays a JPEG', () {
      expect(
        resolveOutputFormat(
          ImageFormat.sameAsOriginal,
          const SourceImageInfo(width: 1, height: 1, formatName: 'JPG'),
        ),
        ImageFormat.jpeg,
      );
    });

    test(
      'a format nobody can name becomes JPEG, which every engine writes',
      () {
        expect(
          resolveOutputFormat(
            ImageFormat.sameAsOriginal,
            const SourceImageInfo(width: 1, height: 1, formatName: 'HEIC'),
          ),
          ImageFormat.jpeg,
        );
      },
    );

    test('a chosen format is left alone', () {
      expect(resolveOutputFormat(ImageFormat.webp, null), ImageFormat.webp);
    });
  });

  test(
    'the pure-Dart engine says WebP is not its job instead of crashing',
    () async {
      final img.Image picture = img.Image(width: 40, height: 30)
        ..clear(img.ColorRgb8(10, 20, 30));
      final Uint8List raw = Uint8List.fromList(img.encodePng(picture));

      await expectLater(
        const DartImageCompressor().compress(
          source: CompressionSource(bytes: raw, fileName: 'a.png'),
          settings: const ImageCompressionSettings(format: ImageFormat.webp),
        ),
        throwsA(
          isA<CompressionFailure>().having(
            (CompressionFailure failure) => failure.code,
            'code',
            CompressionFailureCode.unsupportedFormat,
          ),
        ),
      );
    },
  );
}
