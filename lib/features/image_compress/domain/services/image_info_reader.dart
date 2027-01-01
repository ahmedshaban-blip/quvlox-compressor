import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../entities/source_image_info.dart';

/// Reads an image's dimensions and format from its header, without decoding
/// the pixels: the screen can say "4000 × 3000, JPG" before anything runs,
/// and a 50 MP photo does not cost 200 MB of memory to describe.
SourceImageInfo? readImageInfo(Uint8List bytes) {
  final String? formatName = _formatName(bytes);
  final img.Decoder? decoder = img.findDecoderForData(bytes);
  if (decoder == null) return null;
  final img.DecodeInfo? header = decoder.startDecode(bytes);
  if (header == null) return null;
  return SourceImageInfo(
    width: header.width,
    height: header.height,
    formatName: formatName ?? '?',
    hasAlpha: _pngHasAlpha(bytes),
  );
}

/// A PNG says in its header whether it has an alpha channel: colour type 4 or
/// 6 means transparency, and JPEG cannot keep it.
bool _pngHasAlpha(Uint8List bytes) {
  if (bytes.length < 26) return false;
  final bool isPng = bytes[0] == 0x89 && bytes[1] == 0x50;
  if (!isPng) return false;
  final int colourType = bytes[25];
  return colourType == 4 || colourType == 6;
}

/// The format, read from the first bytes rather than guessed from the name:
/// a .jpg that is really a PNG is a real thing people send.
String? _formatName(Uint8List bytes) {
  if (bytes.length < 12) return null;
  if (bytes[0] == 0xFF && bytes[1] == 0xD8) return 'JPG';
  if (bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47) {
    return 'PNG';
  }
  if (bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return 'WebP';
  }
  if (bytes[4] == 0x66 &&
      bytes[5] == 0x74 &&
      bytes[6] == 0x79 &&
      bytes[7] == 0x70) {
    return 'HEIC';
  }
  return null;
}
