import 'dart:typed_data';

import 'image_format.dart';

/// The result: the new bytes, how big they are, and how much was saved.
class CompressedImage {
  const CompressedImage({
    required this.bytes,
    required this.width,
    required this.height,
    required this.format,
    required this.originalByteSize,
  });

  final Uint8List bytes;
  final int width;
  final int height;
  final ImageFormat format;
  final int originalByteSize;

  int get byteSize => bytes.length;

  int get savedBytes => originalByteSize - byteSize;

  /// The share of the original that is gone, 0 to 1. Negative when the
  /// "compressed" file came out bigger, which a tiny already-tight file can do.
  double get savedFraction =>
      originalByteSize == 0 ? 0 : savedBytes / originalByteSize;
}
