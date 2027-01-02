import 'package:equatable/equatable.dart';

import '../../../image_compress/domain/entities/compressed_image.dart';
import '../../../image_compress/domain/entities/compression_failure.dart';
import '../../../image_compress/domain/entities/compression_source.dart';
import '../../../image_compress/domain/entities/image_compression_settings.dart';

/// Where one file in a batch has got to.
enum BatchItemStatus { waiting, running, done, failed, cancelled }

/// One file in a batch, with its own state.
///
/// A batch is a list of these: one failure marks one item and the rest carry
/// on, which is the whole point of a queue.
class BatchItem extends Equatable {
  const BatchItem({
    required this.source,
    required this.settings,
    this.status = BatchItemStatus.waiting,
    this.result,
    this.failureCode,
  });

  final CompressionSource source;
  final ImageCompressionSettings settings;
  final BatchItemStatus status;
  final CompressedImage? result;
  final CompressionFailureCode? failureCode;

  bool get isFinished =>
      status == BatchItemStatus.done ||
      status == BatchItemStatus.failed ||
      status == BatchItemStatus.cancelled;

  String get outputFileName {
    final CompressedImage? compressed = result;
    if (compressed == null) return source.fileName;
    return '${source.baseName}-compressed.${compressed.format.extension}';
  }

  BatchItem copyWith({
    BatchItemStatus? status,
    CompressedImage? result,
    CompressionFailureCode? failureCode,
  }) {
    return BatchItem(
      source: source,
      settings: settings,
      status: status ?? this.status,
      result: result ?? this.result,
      failureCode: failureCode ?? this.failureCode,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    source,
    settings,
    status,
    result,
    failureCode,
  ];
}
