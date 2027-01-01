import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// The result of a video compression.
class CompressedVideo extends Equatable {
  const CompressedVideo({
    required this.byteSize,
    required this.originalByteSize,
    required this.width,
    required this.height,
    this.path,
    this.bytes,
  });

  final int byteSize;
  final int originalByteSize;
  final int width;
  final int height;

  /// Where the file is, on a platform with a file system.
  final String? path;

  /// The file itself, on the web.
  final Uint8List? bytes;

  int get savedBytes => originalByteSize - byteSize;

  double get savedFraction =>
      originalByteSize == 0 ? 0 : savedBytes / originalByteSize;

  @override
  List<Object?> get props => <Object?>[
    byteSize,
    originalByteSize,
    width,
    height,
    path,
  ];
}
