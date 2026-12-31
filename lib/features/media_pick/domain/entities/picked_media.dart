import 'dart:typed_data';

/// A file the user chose, as it arrived.
///
/// [bytes] are what the compressor reads; [path] is kept because a video in
/// P2 will be handed to an engine by path rather than by copy.
class PickedMedia {
  const PickedMedia({required this.fileName, required this.bytes, this.path});

  final String fileName;
  final Uint8List bytes;
  final String? path;

  int get byteSize => bytes.length;
}
