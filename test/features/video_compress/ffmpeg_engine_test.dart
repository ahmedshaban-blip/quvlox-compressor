import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/video_compress/data/ffmpeg_video_engine_io.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/compressed_video.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_compression_settings.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_info.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_options.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_preset.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_source.dart';
import 'package:quvlox_compressor/features/video_compress/domain/services/video_compressor.dart';

/// The desktop engine, run for real against the FFmpeg on this machine.
///
/// This is the same code Windows runs, only on a different host: the probe, the
/// arguments, the progress parsing and the output are all exercised, and the
/// result is opened again to prove it is a real video of the right size.
void main() {
  final bool hasFfmpeg = _canRun('ffmpeg') && _canRun('ffprobe');

  late Directory work;
  late String sourcePath;
  late String longPath;

  setUpAll(() {
    if (!hasFfmpeg) return;
    work = Directory.systemTemp.createTempSync('quvlox-ffmpeg-test');
    sourcePath = '${work.path}/source.mp4';
    longPath = '${work.path}/long.mp4';
    // A deliberately fat source: a compressor can only be shown to shrink
    // something that has room to shrink.
    final ProcessResult made = Process.runSync('ffmpeg', <String>[
      '-y',
      '-f',
      'lavfi',
      '-i',
      'testsrc2=duration=3:size=640x480:rate=15',
      '-f',
      'lavfi',
      '-i',
      'sine=frequency=440:duration=3',
      '-c:v',
      'libx264',
      '-b:v',
      '4000k',
      '-minrate',
      '4000k',
      '-maxrate',
      '4000k',
      '-bufsize',
      '8M',
      '-pix_fmt',
      'yuv420p',
      '-c:a',
      'aac',
      '-shortest',
      sourcePath,
    ]);
    expect(made.exitCode, 0, reason: '${made.stderr}');
    final ProcessResult madeLong = Process.runSync('ffmpeg', <String>[
      '-y',
      '-f',
      'lavfi',
      '-i',
      'testsrc2=duration=20:size=1280x720:rate=30',
      '-c:v',
      'libx264',
      '-b:v',
      '6000k',
      '-pix_fmt',
      'yuv420p',
      longPath,
    ]);
    expect(madeLong.exitCode, 0, reason: '${madeLong.stderr}');
  });

  tearDownAll(() {
    if (!hasFfmpeg) return;
    if (work.existsSync()) work.deleteSync(recursive: true);
  });

  test('the probe reads a real file', () async {
    final VideoInfo info = await FfmpegVideoEngine().probe(
      VideoSource(fileName: 'source.mp4', path: sourcePath),
    );

    expect(info.width, 640);
    expect(info.height, 480);
    expect(info.duration.inMilliseconds, closeTo(3000, 400));
    expect(info.hasAudio, isTrue);
    expect(info.codec, 'h264');
  }, skip: hasFfmpeg ? false : 'ffmpeg is not installed here');

  test('a compress produces a smaller file at the capped size, and reports '
      'progress', () async {
    final FfmpegVideoEngine engine = FfmpegVideoEngine();
    final VideoSource source = VideoSource(
      fileName: 'source.mp4',
      path: sourcePath,
    );
    final VideoInfo info = await engine.probe(source);

    final List<double> progress = <double>[];
    final CompressedVideo result = await engine.compress(
      source: source,
      // A real encode at a chosen size: 640x480 into 360 lines gives 480x360.
      settings: const VideoCompressionSettings(
        preset: VideoPreset.low,
        options: VideoOptions(resolution: VideoResolution.p360),
      ),
      info: info,
      onProgress: progress.add,
    );

    expect(result.path, isNotNull);
    expect(File(result.path!).existsSync(), isTrue);
    expect(result.width, 480);
    expect(result.height, 360);
    expect(result.byteSize, lessThan(result.originalByteSize));
    expect(result.savedFraction, greaterThan(0));
    expect(progress, isNotEmpty);
    expect(progress.last, greaterThan(0.5));

    // The output is a real video, not a truncated file: probe it again.
    final VideoInfo produced = await engine.probe(
      VideoSource(fileName: 'out.mp4', path: result.path),
    );
    expect(produced.width, 480);
    expect(produced.duration.inMilliseconds, closeTo(3000, 600));
  }, skip: hasFfmpeg ? false : 'ffmpeg is not installed here');

  test('cancelling a running compress is a cancel, not a failure', () async {
    final FfmpegVideoEngine engine = FfmpegVideoEngine();
    final VideoSource source = VideoSource(
      fileName: 'long.mp4',
      path: longPath,
    );
    final VideoInfo info = await engine.probe(source);

    final Future<CompressedVideo> running = engine.compress(
      source: source,
      settings: const VideoCompressionSettings(preset: VideoPreset.original),
      info: info,
      onProgress: (double _) {},
    );
    await engine.cancel();

    await expectLater(running, throwsA(isA<VideoCompressionCancelled>()));
  }, skip: hasFfmpeg ? false : 'ffmpeg is not installed here');
}

bool _canRun(String binary) {
  try {
    final ProcessResult result = Process.runSync(binary, <String>['-version']);
    return result.exitCode == 0;
  } on ProcessException {
    return false;
  }
}
