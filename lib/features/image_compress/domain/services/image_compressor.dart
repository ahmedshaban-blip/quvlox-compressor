import '../entities/compressed_image.dart';
import '../entities/compression_source.dart';
import '../entities/image_compression_settings.dart';

/// Compresses one image, on whatever engine the platform has.
///
/// The screens depend on this, never on a package, so the engine can be
/// swapped per platform without a widget noticing.
abstract interface class ImageCompressor {
  Future<CompressedImage> compress({
    required CompressionSource source,
    required ImageCompressionSettings settings,
  });
}
