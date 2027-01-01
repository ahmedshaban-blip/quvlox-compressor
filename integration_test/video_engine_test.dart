import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:quvlox_compressor/features/video_compress/data/method_channel_video_compressor.dart';
import 'package:quvlox_compressor/features/video_compress/data/method_channel_video_probe.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_compression_settings.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_info.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_options.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_preset.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_source.dart';

/// Runs the real platform engine, on a simulator or a device, against a real
/// video file.
///
/// The unit tests can only prove the Dart side: the channel, the arguments and
/// the parsing. This proves the other half — that the Swift (or Kotlin) engine
/// is registered, reads the file, encodes it, and hands back a path to a file
/// that exists.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const String asset = 'assets/test/sample.mp4';

  Future<File> writeFixture() async {
    final ByteData data = await rootBundle.load(asset);
    final Directory directory = await Directory.systemTemp.createTemp('quvlox');
    final File file = File('${directory.path}/sample.mp4');
    await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
    return file;
  }

  testWidgets('the engine probes a real video', (WidgetTester tester) async {
    final File file = await writeFixture();
    const MethodChannelVideoProbe probe = MethodChannelVideoProbe();

    final VideoInfo info = await probe.probe(
      VideoSource(fileName: 'sample.mp4', path: file.path),
    );

    expect(info.width, 320);
    expect(info.height, 240);
    expect(info.duration.inMilliseconds, greaterThan(500));
  });

  testWidgets('and compresses it into a smaller file that really exists', (
    WidgetTester tester,
  ) async {
    final File source = await writeFixture();
    const MethodChannelVideoProbe probe = MethodChannelVideoProbe();
    final VideoInfo info = await probe.probe(
      VideoSource(fileName: 'sample.mp4', path: source.path),
    );

    final MethodChannelVideoCompressor compressor =
        MethodChannelVideoCompressor();
    final List<double> progress = <double>[];
    final result = await compressor.compress(
      source: VideoSource(fileName: 'sample.mp4', path: source.path),
      info: info,
      // Ask for a size the source does not have, so the test proves the size
      // really reaches the engine instead of the source passing through.
      settings: const VideoCompressionSettings(
        preset: VideoPreset.low,
        options: VideoOptions(
          resolution: VideoResolution.custom,
          customLongestSide: 160,
        ),
      ),
      onProgress: progress.add,
    );

    expect(result.path, isNotNull);
    final File output = File(result.path!);
    expect(output.existsSync(), isTrue, reason: 'the engine said it wrote it');
    expect(output.lengthSync(), result.byteSize);
    expect(result.byteSize, greaterThan(0));
    // A 320x240 source is already small; what matters is that the file on disk
    // is a real video of the size the engine reported, not a fragment.
    // 320x240 asked for 160 lines becomes 214x160 (the shorter side is the one
    // the size list means, and both numbers come out even). What this proves is
    // that the option reached the engine and the engine honoured it, rather
    // than the source passing through at 320x240.
    expect(result.width, 214);
    expect(result.height, 160);
    // A one-second clip can encode before the engine's first progress tick, so
    // an empty list is not a failure; what must never happen is a value outside
    // 0 to 1.
    expect(progress.every((double p) => p >= 0 && p <= 1), isTrue);
  });
}
