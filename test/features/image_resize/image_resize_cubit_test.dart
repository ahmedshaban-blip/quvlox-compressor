import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/image_resize/domain/entities/resized_image.dart';
import 'package:quvlox_compressor/features/image_resize/domain/entities/resize_failure.dart';
import 'package:quvlox_compressor/features/image_resize/domain/entities/resize_options.dart';
import 'package:quvlox_compressor/features/image_resize/domain/entities/resize_source.dart';
import 'package:quvlox_compressor/features/image_resize/domain/entities/resize_source_info.dart';
import 'package:quvlox_compressor/features/image_resize/domain/entities/social_resize_preset.dart';
import 'package:quvlox_compressor/features/image_resize/domain/services/image_resizer.dart';
import 'package:quvlox_compressor/features/image_resize/presentation/logic/image_resize_cubit.dart';
import 'package:quvlox_compressor/features/image_resize/presentation/logic/image_resize_state.dart';

class _FakeResizer implements ImageResizer {
  _FakeResizer({
    this.width = 320,
    this.height = 200,
    this.resizeGate,
    this.inspectFailure,
    this.resizeFailure,
  });

  final int width;
  final int height;
  final Completer<void>? resizeGate;
  final ResizeFailure? inspectFailure;
  final ResizeFailure? resizeFailure;
  int inspectCalls = 0;
  int resizeCalls = 0;
  ResizeOptions? lastOptions;

  @override
  Future<ResizeSourceInfo> inspect(Uint8List sourceBytes) async {
    inspectCalls++;
    if (inspectFailure != null) throw inspectFailure!;
    return ResizeSourceInfo(
      width: width,
      height: height,
      format: ResizeOutputFormat.png,
      byteSize: sourceBytes.length,
    );
  }

  @override
  Future<ResizedImage> resize({
    required Uint8List sourceBytes,
    required ResizeOptions options,
  }) async {
    resizeCalls++;
    lastOptions = options;
    if (resizeGate != null) await resizeGate!.future;
    if (resizeFailure != null) throw resizeFailure!;
    return ResizedImage(
      bytes: Uint8List.fromList(<int>[1, 2]),
      width: options.targetWidth,
      height: options.targetHeight,
      originalWidth: width,
      originalHeight: height,
      originalByteSize: sourceBytes.length,
      format: options.outputFormat,
    );
  }
}

void main() {
  final ResizeSource source = ResizeSource(
    bytes: Uint8List.fromList(<int>[1, 2, 3]),
    fileName: 'source.png',
  );

  test('choosing then running emits Ready, Running, then Done', () async {
    final Completer<void> gate = Completer<void>();
    final ImageResizeCubit cubit = ImageResizeCubit(
      _FakeResizer(resizeGate: gate),
    );
    final List<ImageResizeState> emitted = <ImageResizeState>[];
    final StreamSubscription<ImageResizeState> subscription = cubit.stream
        .listen(emitted.add);

    await cubit.choose(source);
    expect(cubit.state, isA<ImageResizeReady>());
    final Future<void> running = cubit.run();
    expect(cubit.state, isA<ImageResizeRunning>());
    gate.complete();
    await running;

    expect(cubit.state, isA<ImageResizeDone>());
    expect(emitted.map((ImageResizeState value) => value.runtimeType), <Type>[
      ImageResizeReady,
      ImageResizeRunning,
      ImageResizeDone,
    ]);
    await subscription.cancel();
    await cubit.close();
  });

  test(
    'platform and preset changes update dimensions and upscale warning',
    () async {
      final ImageResizeCubit cubit = ImageResizeCubit(_FakeResizer());
      await cubit.choose(source);
      final ImageResizeReady initial = cubit.state as ImageResizeReady;
      expect(initial.hasUpscaleWarning, isFalse);

      cubit.selectPlatform(SocialResizePlatform.instagram);
      ImageResizeReady ready = cubit.state as ImageResizeReady;
      expect(
        (ready.options.targetWidth, ready.options.targetHeight),
        (1080, 1080),
      );
      expect(ready.hasUpscaleWarning, isTrue);

      cubit.selectPreset(SocialResizePreset.instagram[1]);
      ready = cubit.state as ImageResizeReady;
      expect(
        (ready.options.targetWidth, ready.options.targetHeight),
        (1080, 1350),
      );
      expect(ready.hasUpscaleWarning, isTrue);

      cubit.updateOptions(ready.options.copyWith(allowUpscale: true));
      ready = cubit.state as ImageResizeReady;
      expect(ready.hasUpscaleWarning, isFalse);
      await cubit.close();
    },
  );

  test(
    'dimension edits become a custom size and clamp clears the warning',
    () async {
      final ImageResizeCubit cubit = ImageResizeCubit(_FakeResizer());
      await cubit.choose(source);
      cubit.selectPlatform(SocialResizePlatform.instagram);
      final ImageResizeReady preset = cubit.state as ImageResizeReady;
      cubit.updateOptions(
        preset.options.copyWith(targetWidth: 640, targetHeight: 400),
      );

      ImageResizeReady ready = cubit.state as ImageResizeReady;
      expect(ready.platform, SocialResizePlatform.custom);
      expect(ready.preset, isNull);
      expect(ready.hasUpscaleWarning, isTrue);
      cubit.clampToSource();
      ready = cubit.state as ImageResizeReady;
      expect(
        (ready.options.targetWidth, ready.options.targetHeight),
        (320, 200),
      );
      expect(ready.hasUpscaleWarning, isFalse);
      await cubit.close();
    },
  );

  test('failure transitions retain a typed code', () async {
    final ImageResizeCubit cubit = ImageResizeCubit(
      _FakeResizer(
        resizeFailure: const ResizeFailure(ResizeFailureCode.unsupportedFormat),
      ),
    );
    await cubit.choose(source);
    await cubit.run();

    expect(cubit.state, isA<ImageResizeFailed>());
    expect(
      (cubit.state as ImageResizeFailed).code,
      ResizeFailureCode.unsupportedFormat,
    );
    await cubit.close();
  });

  test('a second run is ignored until the first resize finishes', () async {
    final Completer<void> gate = Completer<void>();
    final _FakeResizer engine = _FakeResizer(resizeGate: gate);
    final ImageResizeCubit cubit = ImageResizeCubit(engine);
    await cubit.choose(source);

    final Future<void> first = cubit.run();
    await cubit.run();
    expect(engine.resizeCalls, 1);
    expect(cubit.state, isA<ImageResizeRunning>());

    gate.complete();
    await first;
    expect(cubit.state, isA<ImageResizeDone>());
    await cubit.close();
  });

  test('closed cubit ignores choosing and reset requests', () async {
    final _FakeResizer engine = _FakeResizer();
    final ImageResizeCubit cubit = ImageResizeCubit(engine);
    await cubit.choose(source);
    final ImageResizeState ready = cubit.state;
    await cubit.close();

    await cubit.choose(source);
    cubit.reset();

    expect(engine.inspectCalls, 1);
    expect(cubit.state, ready);
  });
}
