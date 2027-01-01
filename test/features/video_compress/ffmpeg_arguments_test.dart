import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/video_compress/data/ffmpeg_arguments.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_compression_settings.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_info.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_options.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_preset.dart';

void main() {
  const VideoInfo info = VideoInfo(
    width: 1920,
    height: 1080,
    duration: Duration(seconds: 10),
    frameRate: 30,
    bitrate: 8000000,
    hasAudio: true,
  );

  String value(List<String> args, String flag) {
    final int index = args.indexOf(flag);
    expect(index, isNonNegative, reason: '$flag is present');
    return args[index + 1];
  }

  test(
    'the default is H.264, the preset bitrate, and the picture untouched',
    () {
      final List<String> args = buildVideoArguments(
        settings: const VideoCompressionSettings(preset: VideoPreset.medium),
        info: info,
      );
      expect(value(args, '-c:v'), 'libx264');
      expect(value(args, '-b:v'), '2000k');
      expect(
        value(args, '-vf'),
        'scale=1280:720:force_original_aspect_ratio=decrease',
      );
      expect(args.contains('-r'), isFalse);
      expect(value(args, '-b:a'), '128k');
    },
  );

  test('a chosen size reaches the filter', () {
    final List<String> args = buildVideoArguments(
      settings: const VideoCompressionSettings(
        options: VideoOptions(resolution: VideoResolution.p480),
      ),
      info: info,
    );
    expect(value(args, '-vf'), contains('scale=854:480'));
  });

  test('a square shape crops what does not fit', () {
    final List<String> args = buildVideoArguments(
      settings: const VideoCompressionSettings(
        options: VideoOptions(
          aspectRatio: VideoAspectRatio.r1x1,
          aspectMode: AspectMode.crop,
        ),
      ),
      info: info,
    );
    // The preset still caps the size, so the square is 720, not 1080.
    expect(value(args, '-vf'), endsWith('crop=720:720'));
  });

  test('or pads it with black instead', () {
    final List<String> args = buildVideoArguments(
      settings: const VideoCompressionSettings(
        options: VideoOptions(
          aspectRatio: VideoAspectRatio.r1x1,
          aspectMode: AspectMode.pad,
        ),
      ),
      info: info,
    );
    expect(value(args, '-vf'), contains('pad=1280:1280'));
  });

  test('a frame rate is capped at the source and passed on', () {
    final List<String> args = buildVideoArguments(
      settings: const VideoCompressionSettings(
        options: VideoOptions(frameRate: VideoFrameRate.fps60),
      ),
      info: info,
    );
    // The source is 30, so asking for 60 gives 30 rather than inventing frames.
    expect(value(args, '-r'), '30');
  });

  test('H.265 switches the encoder', () {
    final List<String> args = buildVideoArguments(
      settings: const VideoCompressionSettings(
        options: VideoOptions(codec: VideoCodec.h265),
      ),
      info: info,
    );
    expect(value(args, '-c:v'), 'libx265');
  });

  test('smaller audio and no audio are both honoured', () {
    final List<String> smaller = buildVideoArguments(
      settings: const VideoCompressionSettings(
        options: VideoOptions(audio: AudioOption.reduce),
      ),
      info: info,
    );
    expect(value(smaller, '-b:a'), '64k');

    final List<String> none = buildVideoArguments(
      settings: const VideoCompressionSettings(
        options: VideoOptions(audio: AudioOption.remove),
      ),
      info: info,
    );
    expect(none.contains('-an'), isTrue);
    expect(none.contains('-c:a'), isFalse);
  });

  test('a target size wins over the preset bitrate', () {
    final List<String> args = buildVideoArguments(
      settings: const VideoCompressionSettings(
        options: VideoOptions(targetSizeMb: 5),
      ),
      info: info,
    );
    // 5 MB over 10 seconds is about 4194 kbit a second, less the audio.
    expect(value(args, '-b:v'), '4066k');
  });
}
