import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import 'resize_options.dart';

/// Encoded resized pixels plus the dimensions and source size they came from.
class ResizedImage extends Equatable {
  const ResizedImage({
    required this.bytes,
    required this.width,
    required this.height,
    required this.originalWidth,
    required this.originalHeight,
    required this.originalByteSize,
    required this.format,
  });

  final Uint8List bytes;
  final int width;
  final int height;
  final int originalWidth;
  final int originalHeight;
  final int originalByteSize;
  final ResizeOutputFormat format;

  int get byteSize => bytes.length;

  @override
  List<Object?> get props => <Object?>[
    bytes,
    width,
    height,
    originalWidth,
    originalHeight,
    originalByteSize,
    format,
  ];
}
