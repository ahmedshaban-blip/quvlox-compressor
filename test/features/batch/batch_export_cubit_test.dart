import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/batch/domain/entities/batch_item.dart';
import 'package:quvlox_compressor/features/batch/presentation/logic/batch_export_cubit.dart';
import 'package:quvlox_compressor/features/batch/presentation/logic/batch_export_state.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compressed_image.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_source.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_compression_settings.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_format.dart';
import 'package:quvlox_compressor/features/result/domain/services/result_exporter.dart';

class FakeBatchResultExporter implements ResultExporter {
  FakeBatchResultExporter({this.outcomes = const <String, SaveOutcome>{}});

  final Map<String, SaveOutcome> outcomes;
  final List<String> savedFiles = <String>[];
  final List<String> sharedFiles = <String>[];

  @override
  Future<SaveOutcome> save({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    savedFiles.add(fileName);
    return outcomes[fileName] ?? SaveOutcome.saved;
  }

  @override
  Future<bool> share({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    sharedFiles.add(fileName);
    return true;
  }

  @override
  Future<SaveOutcome> saveVideo({
    required String fileName,
    String? path,
    Uint8List? bytes,
    String mimeType = 'video/mp4',
  }) async => SaveOutcome.saved;

  @override
  Future<bool> shareVideo({
    required String fileName,
    String? path,
    Uint8List? bytes,
    String mimeType = 'video/mp4',
  }) async => true;
}

void main() {
  BatchItem doneItem(String name) => BatchItem(
    source: CompressionSource(bytes: Uint8List(400), fileName: name),
    settings: const ImageCompressionSettings(),
    status: BatchItemStatus.done,
    result: CompressedImage(
      bytes: Uint8List(100),
      width: 10,
      height: 10,
      format: ImageFormat.jpeg,
      originalByteSize: 400,
    ),
  );

  BatchItem failedItem(String name) => BatchItem(
    source: CompressionSource(bytes: Uint8List(400), fileName: name),
    settings: const ImageCompressionSettings(),
    status: BatchItemStatus.failed,
  );

  test('saveAll saves only completed items and skips failed items', () async {
    final FakeBatchResultExporter exporter = FakeBatchResultExporter();
    final BatchExportCubit cubit = BatchExportCubit(exporter);
    final List<BatchItem> items = <BatchItem>[
      doneItem('a.png'),
      failedItem('b.png'),
      doneItem('c.png'),
    ];

    await cubit.saveAll(items);

    expect(exporter.savedFiles, <String>[
      'a-compressed.jpg',
      'c-compressed.jpg',
    ]);
    expect(cubit.state.hasCompletedSaveAll, isTrue);
    expect(cubit.state.savedCount, 2);
    expect(cubit.state.failedCount, 0);
    expect(cubit.state.statusFor(0), BatchItemExportStatus.saved);
    expect(cubit.state.statusFor(1), BatchItemExportStatus.idle);
    expect(cubit.state.statusFor(2), BatchItemExportStatus.saved);
  });

  test('saveAll skips items already saved individually', () async {
    final FakeBatchResultExporter exporter = FakeBatchResultExporter();
    final BatchExportCubit cubit = BatchExportCubit(exporter);
    final List<BatchItem> items = <BatchItem>[
      doneItem('a.png'),
      doneItem('b.png'),
    ];

    await cubit.saveItem(0, items[0]);
    await cubit.saveAll(items);

    expect(exporter.savedFiles, <String>[
      'a-compressed.jpg',
      'b-compressed.jpg',
    ]);
    expect(cubit.state.skippedCount, 1);
    expect(cubit.state.savedCount, 1);
  });

  test('saveAll tracks permission denied and continues', () async {
    final FakeBatchResultExporter exporter = FakeBatchResultExporter(
      outcomes: <String, SaveOutcome>{
        'a-compressed.jpg': SaveOutcome.permissionDenied,
        'b-compressed.jpg': SaveOutcome.saved,
      },
    );
    final BatchExportCubit cubit = BatchExportCubit(exporter);

    await cubit.saveAll(<BatchItem>[doneItem('a.png'), doneItem('b.png')]);

    expect(cubit.state.permissionDenied, isTrue);
    expect(cubit.state.savedCount, 1);
    expect(cubit.state.failedCount, 1);
    expect(cubit.state.statusFor(0), BatchItemExportStatus.permissionDenied);
    expect(cubit.state.statusFor(1), BatchItemExportStatus.saved);
  });

  test('saveItem handles cancelled outcome without marking failed', () async {
    final FakeBatchResultExporter exporter = FakeBatchResultExporter(
      outcomes: <String, SaveOutcome>{
        'a-compressed.jpg': SaveOutcome.cancelled,
      },
    );
    final BatchExportCubit cubit = BatchExportCubit(exporter);

    await cubit.saveItem(0, doneItem('a.png'));

    expect(cubit.state.statusFor(0), BatchItemExportStatus.cancelled);
    expect(cubit.state.permissionDenied, isFalse);
  });

  test('shareItem delegates to exporter', () async {
    final FakeBatchResultExporter exporter = FakeBatchResultExporter();
    final BatchExportCubit cubit = BatchExportCubit(exporter);

    await cubit.shareItem(0, doneItem('a.png'));

    expect(exporter.sharedFiles, <String>['a-compressed.jpg']);
  });
}
