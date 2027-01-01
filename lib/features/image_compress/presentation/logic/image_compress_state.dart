import '../../domain/entities/compressed_image.dart';
import '../../domain/entities/compression_failure.dart';
import '../../domain/entities/compression_source.dart';
import '../../domain/entities/image_compression_settings.dart';
import '../../domain/entities/source_image_info.dart';

/// Where the compress screen is.
sealed class ImageCompressState {
  const ImageCompressState();
}

/// Nothing chosen yet.
class ImageCompressIdle extends ImageCompressState {
  const ImageCompressIdle();
}

/// A file is chosen, the settings are editable, nothing is running.
class ImageCompressReady extends ImageCompressState {
  const ImageCompressReady({
    required this.source,
    required this.settings,
    this.info,
  });

  final CompressionSource source;
  final ImageCompressionSettings settings;

  /// What the file is, when its header could be read.
  final SourceImageInfo? info;
}

/// The engine is working.
class ImageCompressRunning extends ImageCompressState {
  const ImageCompressRunning({required this.source, required this.settings});

  final CompressionSource source;
  final ImageCompressionSettings settings;
}

/// Done, with the result in hand.
class ImageCompressDone extends ImageCompressState {
  const ImageCompressDone({required this.source, required this.result});

  final CompressionSource source;
  final CompressedImage result;
}

/// The engine refused, with a code the screen turns into a message.
class ImageCompressFailed extends ImageCompressState {
  const ImageCompressFailed({required this.source, required this.code});

  final CompressionSource source;
  final CompressionFailureCode code;
}
