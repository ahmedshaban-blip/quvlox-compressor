import '../entities/image_compression_settings.dart';
import '../entities/image_format.dart';
import '../entities/source_image_info.dart';

/// The size the result should have, worked out once so every engine agrees.
///
/// The order is: an exact custom size if one is set, then a percentage of the
/// original, then the cap, and the original when none of them apply. With the
/// aspect locked, the side that was given decides the other one; unlocked, the
/// two numbers are used as they are, which is what "custom width × height"
/// means to a person who typed both.
(int, int) resolveTargetSize({
  required ImageCompressionSettings settings,
  required int width,
  required int height,
}) {
  final int? percent = settings.percent;
  if (percent != null && percent > 0 && percent != 100) {
    final double scale = percent / 100;
    return (_atLeastOne(width * scale), _atLeastOne(height * scale));
  }

  final int? wantedWidth = settings.customWidth;
  final int? wantedHeight = settings.customHeight;
  if (wantedWidth != null || wantedHeight != null) {
    if (settings.lockAspect) {
      if (wantedWidth != null && wantedWidth > 0) {
        return (wantedWidth, _atLeastOne(height * wantedWidth / width));
      }
      if (wantedHeight != null && wantedHeight > 0) {
        return (_atLeastOne(width * wantedHeight / height), wantedHeight);
      }
    } else {
      return (
        _atLeastOne((wantedWidth ?? width).toDouble()),
        _atLeastOne((wantedHeight ?? height).toDouble()),
      );
    }
  }

  final int? cap = settings.maxDimension;
  if (cap != null && cap > 0) {
    final int longest = width >= height ? width : height;
    if (longest > cap) {
      final double scale = cap / longest;
      return (_atLeastOne(width * scale), _atLeastOne(height * scale));
    }
  }

  return (width, height);
}

int _atLeastOne(double value) {
  final int rounded = value.round();
  return rounded < 1 ? 1 : rounded;
}

/// The format the result is really written in: "same as the original" becomes
/// the file's own format when the engine can write it, and JPEG otherwise,
/// because every engine can write JPEG.
ImageFormat resolveOutputFormat(ImageFormat choice, SourceImageInfo? info) {
  if (choice != ImageFormat.sameAsOriginal) return choice;
  return switch (info?.formatName) {
    'PNG' => ImageFormat.png,
    'WebP' => ImageFormat.webp,
    _ => ImageFormat.jpeg,
  };
}
