import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// The image the user selected for resizing.
class ResizeSource extends Equatable {
  const ResizeSource({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;

  int get byteSize => bytes.length;

  String get baseName {
    final int dot = fileName.lastIndexOf('.');
    return dot > 0 ? fileName.substring(0, dot) : fileName;
  }

  @override
  List<Object?> get props => <Object?>[bytes, fileName];
}
