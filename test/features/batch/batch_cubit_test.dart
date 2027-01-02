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

/// An engine that fails for the file names it is told to fail on, and answers
/// normally for the rest.
class ScriptedCompressor implements ImageCompressor {
  ScriptedCompressor({this.failOn = const <String>{}});

  final Set<String> failOn;
  final List<String> seen = <String>[];

  @override
  Future<CompressedImage> compress({
    required CompressionSource source,
    required ImageCompressionSettings settings,
  }) async {
    seen.add(source.fileName);
    if (failOn.contains(source.fileName)) {
      throw const CompressionFailure(CompressionFailureCode.undecodable);
    }
    return CompressedImage(
      bytes: Uint8List(100),
      width: 10,
      height: 10,
      format: ImageFormat.jpeg,
      originalByteSize: 400,
    );
  }
}

void main() {
  CompressionSource file(String name) =>
      CompressionSource(bytes: Uint8List(400), fileName: name);

  const ImageCompressionSettings settings = ImageCompressionSettings();

  test('starts idle', () {
    expect(BatchCubit(ScriptedCompressor()).state, isA<BatchIdle>());
  });

  test('runs every file in order and ends finished', () async {
    final ScriptedCompressor engine = ScriptedCompressor();
    final BatchCubit cubit = BatchCubit(engine);

    await cubit.start(
      sources: <CompressionSource>[file('a.png'), file('b.png'), file('c.png')],
      settings: settings,
    );

    expect(engine.seen, <String>['a.png', 'b.png', 'c.png']);
    final BatchFinished finished = cubit.state as BatchFinished;
    expect(finished.items.length, 3);
    expect(finished.summary.succeeded, 3);
    expect(finished.summary.failed, 0);
    expect(finished.summary.originalBytes, 1200);
    expect(finished.summary.resultBytes, 300);
    expect(finished.summary.savedFraction, closeTo(0.75, 0.001));
  });

  test('one failure marks that file and the rest still run', () async {
    final ScriptedCompressor engine = ScriptedCompressor(
      failOn: <String>{'b.png'},
    );
    final BatchCubit cubit = BatchCubit(engine);

    await cubit.start(
      sources: <CompressionSource>[file('a.png'), file('b.png'), file('c.png')],
      settings: settings,
    );

    expect(engine.seen, <String>['a.png', 'b.png', 'c.png']);
    final BatchFinished finished = cubit.state as BatchFinished;
    expect(finished.items[1].status, BatchItemStatus.failed);
    expect(finished.items[1].failureCode, CompressionFailureCode.undecodable);
    expect(finished.items[0].status, BatchItemStatus.done);
    expect(finished.items[2].status, BatchItemStatus.done);
    expect(finished.summary.succeeded, 2);
    expect(finished.summary.failed, 1);
  });

  test(
    'progress counts what is finished, and the running file is marked',
    () async {
      final BatchCubit cubit = BatchCubit(ScriptedCompressor());
      final List<double> progress = <double>[];
      cubit.stream.listen((BatchState state) {
        if (state is BatchRunning) progress.add(state.progress);
      });

      await cubit.start(
        sources: <CompressionSource>[file('a.png'), file('b.png')],
        settings: settings,
      );
      await Future<void>.delayed(Duration.zero);

      expect(progress.first, 0);
      expect(progress.last, closeTo(0.5, 0.001));
    },
  );

  test('cancelling stops before the next file, keeping what is done', () async {
    final ScriptedCompressor engine = ScriptedCompressor();
    final BatchCubit cubit = BatchCubit(engine);

    final Future<void> running = cubit.start(
      sources: <CompressionSource>[file('a.png'), file('b.png'), file('c.png')],
      settings: settings,
    );
    cubit.cancel();
    await running;

    expect(engine.seen.length, lessThan(3));
    expect(cubit.state, isA<BatchCancelled>());
    final BatchCancelled cancelled = cubit.state as BatchCancelled;
    expect(cancelled.items.first.status, BatchItemStatus.done);
    expect(cancelled.items.last.status, BatchItemStatus.cancelled);
    expect(cancelled.summary.succeeded, 1);
    expect(cancelled.summary.cancelled, 2);
  });

  test('starting again while a batch runs is ignored', () async {
    final ScriptedCompressor engine = ScriptedCompressor();
    final BatchCubit cubit = BatchCubit(engine);

    final Future<void> first = cubit.start(
      sources: <CompressionSource>[file('a.png')],
      settings: settings,
    );
    await cubit.start(
      sources: <CompressionSource>[file('b.png')],
      settings: settings,
    );
    await first;

    expect(engine.seen, <String>['a.png']);
  });

  test('an empty queue does nothing', () async {
    final BatchCubit cubit = BatchCubit(ScriptedCompressor());
    await cubit.start(sources: const <CompressionSource>[], settings: settings);
    expect(cubit.state, isA<BatchIdle>());
  });
}
