import 'image_format.dart';

/// What the user asked for: how small, how sharp, which format.
class ImageCompressionSettings {
  const ImageCompressionSettings({
    this.quality = 80,
    this.maxDimension,
    this.format = ImageFormat.jpeg,
  }) : assert(quality >= 1 && quality <= 100, 'quality is 1 to 100'),
       assert(
         maxDimension == null || maxDimension > 0,
         'maxDimension is null or positive',
       );

  /// 1 to 100. Ignored for PNG, which is lossless.
  final int quality;

  /// The longest side in pixels after resizing, or null to keep the size.
  final int? maxDimension;

  final ImageFormat format;

  ImageCompressionSettings copyWith({
    int? quality,
    int? maxDimension,
    bool clearMaxDimension = false,
    ImageFormat? format,
  }) {
    return ImageCompressionSettings(
      quality: quality ?? this.quality,
      maxDimension: clearMaxDimension
          ? null
          : (maxDimension ?? this.maxDimension),
      format: format ?? this.format,
    );
  }
}
