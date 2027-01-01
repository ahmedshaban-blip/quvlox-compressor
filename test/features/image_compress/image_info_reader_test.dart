import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:quvlox_compressor/features/image_compress/domain/entities/source_image_info.dart';
import 'package:quvlox_compressor/features/image_compress/domain/services/image_info_reader.dart';

void main() {
  final img.Image picture = img.Image(width: 640, height: 480)
    ..clear(img.ColorRgb8(120, 30, 200));

  test('a JPEG says its pixels and its format', () {
    final SourceImageInfo? info = readImageInfo(
      Uint8List.fromList(img.encodeJpg(picture)),
    );
    expect(info, isNotNull);
    expect(info!.width, 640);
    expect(info.height, 480);
    expect(info.formatName, 'JPG');
    expect(info.aspectRatio, '4:3');
  });

  test('a PNG says its pixels and its format', () {
    final SourceImageInfo? info = readImageInfo(
      Uint8List.fromList(img.encodePng(picture)),
    );
    expect(info!.formatName, 'PNG');
    expect(info.width, 640);
  });

  test('bytes that are not an image come back as nothing, not a crash', () {
    expect(readImageInfo(Uint8List.fromList(<int>[1, 2, 3, 4, 5])), isNull);
    expect(readImageInfo(Uint8List(0)), isNull);
  });

  test('the aspect ratio is the small whole-number pair a person writes', () {
    expect(
      const SourceImageInfo(
        width: 1920,
        height: 1080,
        formatName: 'JPG',
      ).aspectRatio,
      '16:9',
    );
    expect(
      const SourceImageInfo(
        width: 1080,
        height: 1350,
        formatName: 'PNG',
      ).aspectRatio,
      '4:5',
    );
  });
}
