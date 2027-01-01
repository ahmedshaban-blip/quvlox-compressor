/// The formats the compressor can write.
///
/// Only the two the pure-Dart engine can encode; WebP waits until a platform
/// engine can write it, so the app never offers a format it cannot produce.
enum ImageFormat {
  jpeg('image/jpeg', 'jpg'),
  png('image/png', 'png'),
  webp('image/webp', 'webp'),

  /// Whatever the file already was, when the engine can write it.
  sameAsOriginal('', '');

  const ImageFormat(this.mimeType, this.extension);

  final String mimeType;
  final String extension;

  /// JPEG and WebP take a quality; PNG is lossless, so the slider means
  /// nothing for it.
  bool get isLossy => this == ImageFormat.jpeg || this == ImageFormat.webp;
}
