import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compressed_image.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_failure.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_source.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_compression_settings.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_format.dart';
import 'package:quvlox_compressor/features/image_compress/domain/services/image_compressor.dart';
import 'package:quvlox_compressor/features/image_compress/presentation/logic/image_compress_cubit.dart';
import 'package:quvlox_compressor/features/image_compress/presentation/logic/image_compress_state.dart';

/// An engine that answers however the test needs it to.
class FakeCompressor implements ImageCompressor {
  FakeCompressor({this.failure, this.gate});

  final CompressionFailure? failure;
  final Completer<void>? gate;
  int calls = 0;
  ImageCompressionSettings? lastSettings;

  @override
  Future<CompressedImage> compress({
    required CompressionSource source,
    required ImageCompressionSettings settings,
  }) async {
    calls++;
    lastSettings = settings;
    if (gate != null) await gate!.future;
    if (failure != null) throw failure!;
    return CompressedImage(
      bytes: Uint8List(100),
      width: 10,
      height: 10,
      format: settings.format,
      originalByteSize: source.byteSize,
    );
  }
}

void main() {
  final CompressionSource source = CompressionSource(
    bytes: Uint8List(400),
    fileName: 'photo.png',
  );

  test('starts idle', () {
    expect(
      ImageCompressCubit(FakeCompressor()).state,
      isA<ImageCompressIdle>(),
    );
  });

  test('choosing a file makes it ready with the default settings', () {
    final ImageCompressCubit cubit = ImageCompressCubit(FakeCompressor());
    cubit.choose(source);

    final ImageCompressState state = cubit.state;
    expect(state, isA<ImageCompressReady>());
    expect((state as ImageCompressReady).source, source);
    expect(state.settings.quality, 80);
    expect(state.settings.format, ImageFormat.jpeg);
  });

  test('settings only change while a file is chosen', () {
    final ImageCompressCubit cubit = ImageCompressCubit(FakeCompressor());
    cubit.updateSettings(const ImageCompressionSettings(quality: 20));
    expect(cubit.state, isA<ImageCompressIdle>());

    cubit.choose(source);
    cubit.updateSettings(
      const ImageCompressionSettings(quality: 20, maxDimension: 720),
    );
    final ImageCompressReady ready = cubit.state as ImageCompressReady;
    expect(ready.settings.quality, 20);
    expect(ready.settings.maxDimension, 720);
    expect(ready.source, source);
  });

  test(
    'running goes to running then done, and hands the settings over',
    () async {
      final FakeCompressor engine = FakeCompressor();
      final ImageCompressCubit cubit = ImageCompressCubit(engine);
      cubit.choose(source);
      cubit.updateSettings(const ImageCompressionSettings(quality: 45));

      final Future<void> running = cubit.run();
      expect(cubit.state, isA<ImageCompressRunning>());
      await running;

      final ImageCompressDone done = cubit.state as ImageCompressDone;
      expect(done.result.byteSize, 100);
      expect(done.result.savedBytes, 300);
      expect(engine.lastSettings?.quality, 45);
    },
  );

  test('a failure comes back as a code the screen can translate', () async {
    final ImageCompressCubit cubit = ImageCompressCubit(
      FakeCompressor(
        failure: const CompressionFailure(CompressionFailureCode.undecodable),
      ),
    );
    cubit.choose(source);
    await cubit.run();

    final ImageCompressFailed failed = cubit.state as ImageCompressFailed;
    expect(failed.code, CompressionFailureCode.undecodable);
    expect(failed.source, source);
  });

  test('a second run while one is in flight is ignored', () async {
    final Completer<void> gate = Completer<void>();
    final FakeCompressor engine = FakeCompressor(gate: gate);
    final ImageCompressCubit cubit = ImageCompressCubit(engine);
    cubit.choose(source);

    final Future<void> first = cubit.run();
    await cubit.run();
    expect(engine.calls, 1);

    gate.complete();
    await first;
    expect(cubit.state, isA<ImageCompressDone>());
  });

  test('nothing is emitted after the cubit is closed', () async {
    final ImageCompressCubit cubit = ImageCompressCubit(FakeCompressor());
    cubit.choose(source);
    await cubit.close();
    cubit.choose(source);
    cubit.reset();
    expect(cubit.state, isA<ImageCompressReady>());
  });

  test('reset returns to idle', () {
    final ImageCompressCubit cubit = ImageCompressCubit(FakeCompressor());
    cubit.choose(source);
    cubit.reset();
    expect(cubit.state, isA<ImageCompressIdle>());
  });
}
