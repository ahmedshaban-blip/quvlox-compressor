import 'dart:typed_data';

import '../entities/resized_image.dart';
import '../entities/resize_options.dart';
import '../entities/resize_source_info.dart';

/// Turns source bytes and resize choices into an encoded image.
abstract interface class ImageResizer {
  Future<ResizeSourceInfo> inspect(Uint8List sourceBytes);

  Future<ResizedImage> resize({
    required Uint8List sourceBytes,
    required ResizeOptions options,
  });
}
