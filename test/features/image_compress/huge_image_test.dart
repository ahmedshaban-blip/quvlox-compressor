import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/image_compress/data/dart_image_compressor.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_failure.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_source.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_compression_settings.dart';

void main() {
  test(
    'a file too big to decode whole is refused with a reason, not a crash',
    () async {
      // One byte over the ceiling: the point is the branch, not the content.
      final Uint8List enormous = Uint8List(
        ImageCompressionSettings.maxSourceBytes + 1,
      );
      await expectLater(
        const DartImageCompressor().compress(
          source: CompressionSource(bytes: enormous, fileName: 'scan.png'),
          settings: const ImageCompressionSettings(),
        ),
        throwsA(
          isA<CompressionFailure>().having(
            (CompressionFailure failure) => failure.code,
            'code',
            CompressionFailureCode.tooLarge,
          ),
        ),
      );
    },
  );
}
