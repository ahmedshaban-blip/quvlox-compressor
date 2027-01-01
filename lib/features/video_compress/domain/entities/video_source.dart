import 'dart:typed_data';

/// A video the user chose.
///
/// A phone and a desktop hand the engine a path, because a video is too big to
/// copy around; the web hands it the bytes, because there is no path there.
class VideoSource {
  const VideoSource({required this.fileName, this.path, this.bytes})
    : assert(path != null || bytes != null, 'a video is a path or bytes');

  final String fileName;
  final String? path;
  final Uint8List? bytes;

  bool get isBytes => bytes != null;

  int get byteSize => bytes?.length ?? 0;

  String get baseName {
    final int dot = fileName.lastIndexOf('.');
    return dot > 0 ? fileName.substring(0, dot) : fileName;
  }
}
