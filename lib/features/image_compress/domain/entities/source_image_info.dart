/// What an image is before anything is done to it: the pixels it has and the
/// format it arrived in.
class SourceImageInfo {
  const SourceImageInfo({
    required this.width,
    required this.height,
    required this.formatName,
    this.hasAlpha = false,
  });

  final int width;
  final int height;

  /// The format as a person says it: JPG, PNG, WebP, HEIC, or the raw tag when
  /// the header says something unusual.
  final String formatName;

  /// True when the file carries transparency, which JPEG cannot keep.
  final bool hasAlpha;

  /// The width and height in their smallest whole numbers, as a person writes
  /// an aspect ratio: 3:2, not 1.5.
  String get aspectRatio {
    int a = width;
    int b = height;
    while (b != 0) {
      final int t = b;
      b = a % b;
      a = t;
    }
    final int divisor = a == 0 ? 1 : a;
    return '${width ~/ divisor}:${height ~/ divisor}';
  }
}
