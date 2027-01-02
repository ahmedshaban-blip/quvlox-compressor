import 'package:equatable/equatable.dart';

import 'resize_options.dart';

/// Oriented source dimensions and the format detected from its byte header.
class ResizeSourceInfo extends Equatable {
  const ResizeSourceInfo({
    required this.width,
    required this.height,
    required this.format,
    required this.byteSize,
  });

  final int width;
  final int height;
  final ResizeOutputFormat format;
  final int byteSize;

  @override
  List<Object?> get props => <Object?>[width, height, format, byteSize];
}
