import 'dart:typed_data';

/// The image handed to the compressor: the bytes and the name they arrived
/// under, so a saved file can keep a recognisable name.
class CompressionSource {
  const CompressionSource({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;

  int get byteSize => bytes.length;

  /// The name without its extension, which is what a result file is built on.
  String get baseName {
    final int dot = fileName.lastIndexOf('.');
    return dot > 0 ? fileName.substring(0, dot) : fileName;
  }
}
