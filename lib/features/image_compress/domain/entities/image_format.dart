/// The formats the compressor can write.
///
/// Only the two the pure-Dart engine can encode; WebP waits until a platform
/// engine can write it, so the app never offers a format it cannot produce.
enum ImageFormat {
  jpeg('image/jpeg', 'jpg'),
  png('image/png', 'png');

  const ImageFormat(this.mimeType, this.extension);

  final String mimeType;
  final String extension;

  /// PNG is lossless, so a quality value means nothing for it.
  bool get isLossy => this == ImageFormat.jpeg;
}
