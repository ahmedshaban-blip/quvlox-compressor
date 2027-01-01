import 'image_format.dart';

/// What the user asked for: how small, how sharp, which format.
class ImageCompressionSettings {
  /// The largest file this app will decode in memory. A 200 MB image is not a
  /// photograph anybody took; it is a scan or a panorama, and decoding it
  /// whole on a phone ends in the system killing the app. Saying so is kinder.
  static const int maxSourceBytes = 200 * 1024 * 1024;

  const ImageCompressionSettings({
    this.quality = 80,
    this.maxDimension,
    this.format = ImageFormat.jpeg,
    this.percent,
    this.customWidth,
    this.customHeight,
    this.lockAspect = true,
    this.keepMetadata = false,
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

  /// Shrink to this share of the original size, when set: 75, 50 or 25.
  final int? percent;

  /// An exact size, when set. With [lockAspect] the picture keeps its
  /// proportions and the other side follows.
  final int? customWidth;
  final int? customHeight;
  final bool lockAspect;

  /// Off by default: a phone photo carries its location, and a compressor has
  /// no business passing that on without being asked.
  final bool keepMetadata;

  /// True when the size comes from [percent] or the custom fields rather than
  /// from a cap.
  bool get hasSizeMode => percent != null || customWidth != null;

  ImageCompressionSettings copyWith({
    int? quality,
    int? maxDimension,
    bool clearMaxDimension = false,
    ImageFormat? format,
    int? percent,
    int? customWidth,
    int? customHeight,
    bool? lockAspect,
    bool? keepMetadata,
    bool clearSizeMode = false,
  }) {
    return ImageCompressionSettings(
      quality: quality ?? this.quality,
      maxDimension: clearMaxDimension
          ? null
          : (maxDimension ?? this.maxDimension),
      format: format ?? this.format,
      percent: clearSizeMode ? null : (percent ?? this.percent),
      customWidth: clearSizeMode ? null : (customWidth ?? this.customWidth),
      customHeight: clearSizeMode ? null : (customHeight ?? this.customHeight),
      lockAspect: lockAspect ?? this.lockAspect,
      keepMetadata: keepMetadata ?? this.keepMetadata,
    );
  }
}
