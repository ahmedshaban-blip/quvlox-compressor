import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/batch/domain/entities/batch_item.dart';
import 'package:quvlox_compressor/features/batch/presentation/logic/batch_cubit.dart';
import 'package:quvlox_compressor/features/batch/presentation/logic/batch_state.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compressed_image.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_failure.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_source.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_compression_settings.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_format.dart';
import 'package:quvlox_compressor/features/image_compress/domain/services/image_compressor.dart';

class _SelectiveFailCompressor implements ImageCompressor {
  @override
  Future<CompressedImage> compress({
    required CompressionSource source,
    required ImageCompressionSettings settings,
  }) async {
    if (source.fileName.startsWith('bad')) {
      throw const CompressionFailure(CompressionFailureCode.undecodable);
    }
    return CompressedImage(
      bytes: Uint8List.fromList(<int>[1, 2, 3]),
      originalByteSize: source.byteSize,
      width: 100,
      height: 100,
      format: ImageFormat.jpeg,
    );
  }
}

void main() {
  final List<CompressionSource> sources = <CompressionSource>[
    CompressionSource(bytes: Uint8List.fromList(<int>[1]), fileName: 'bad.jpg'),
    CompressionSource(
      bytes: Uint8List.fromList(<int>[2]),
      fileName: 'good.jpg',
    ),
  ];

  test('continues remaining items when continueOnError is true', () async {
    final BatchCubit cubit = BatchCubit(_SelectiveFailCompressor());
    await cubit.start(
      sources: sources,
      settings: const ImageCompressionSettings(),
      continueOnError: true,
    );
    final BatchFinished state = cubit.state as BatchFinished;
    expect(state.items[0].status, BatchItemStatus.failed);
    expect(state.items[1].status, BatchItemStatus.done);
    await cubit.close();
  });

  test('stops after first failure when continueOnError is false', () async {
    final BatchCubit cubit = BatchCubit(_SelectiveFailCompressor());
    await cubit.start(
      sources: sources,
      settings: const ImageCompressionSettings(),
      continueOnError: false,
    );
    final BatchFinished state = cubit.state as BatchFinished;
    expect(state.items[0].status, BatchItemStatus.failed);
    expect(state.items[1].status, BatchItemStatus.waiting);
    await cubit.close();
  });
}
