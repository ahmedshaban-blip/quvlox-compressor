import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_info.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_options.dart';

void main() {
  VideoInfo video({
    int width = 1920,
    int height = 1080,
    int seconds = 10,
    int? frameRate = 30,
    int? bitrate = 8000000,
  }) => VideoInfo(
    width: width,
    height: height,
    duration: Duration(seconds: seconds),
    frameRate: frameRate,
    bitrate: bitrate,
  );

  group('size', () {
    test('a resolution list caps the longest side and keeps the shape', () {
      final (int, int) size = const VideoOptions(
        resolution: VideoResolution.p720,
      ).sizeFor(video());
      expect(size, (1280, 720));
    });

    test('a portrait video is capped on its height', () {
      final (int, int) size = const VideoOptions(
        resolution: VideoResolution.p720,
      ).sizeFor(video(width: 1080, height: 1920));
      expect(size, (720, 1280));
    });

    test('never upscales a video smaller than the choice', () {
      final (int, int) size = const VideoOptions(
        resolution: VideoResolution.p1080,
      ).sizeFor(video(width: 640, height: 360));
      expect(size, (640, 360));
    });

    test('a custom size is the shorter side, never an upscale', () {
      // 500 is the shorter side, so a 1920x1080 video becomes 888x500.
      final (int, int) size = const VideoOptions(
        resolution: VideoResolution.custom,
        customLongestSide: 500,
      ).sizeFor(video());
      expect(size, (890, 500));
    });

    test('a square shape crops the sides off a wide video', () {
      final (int, int) size = const VideoOptions(
        aspectRatio: VideoAspectRatio.r1x1,
        aspectMode: AspectMode.crop,
      ).sizeFor(video());
      expect(size, (1080, 1080));
    });

    test('a square shape pads a wide video instead of cutting it', () {
      final (int, int) size = const VideoOptions(
        aspectRatio: VideoAspectRatio.r1x1,
        aspectMode: AspectMode.pad,
      ).sizeFor(video());
      expect(size, (1920, 1920));
    });

    test('a vertical shape crops a wide video to 9:16', () {
      final (int, int) size = const VideoOptions(
        aspectRatio: VideoAspectRatio.r9x16,
      ).sizeFor(video());
      expect(size, (608, 1080));
    });

    test('both numbers are even, because encoders want that', () {
      final (int, int) size = const VideoOptions(
        resolution: VideoResolution.custom,
        customLongestSide: 333,
      ).sizeFor(video(width: 1000, height: 333));
      expect(size.$1.isEven, isTrue);
      expect(size.$2.isEven, isTrue);
    });
  });

  group('frame rate', () {
    test('the choice is used when the source has more', () {
      expect(
        const VideoOptions(frameRate: VideoFrameRate.fps24)
            .frameRateFor(video()),
        24,
      );
    });

    test('never above the source', () {
      expect(
        const VideoOptions(frameRate: VideoFrameRate.fps60)
            .frameRateFor(video(frameRate: 30)),
        30,
      );
    });

    test('original keeps whatever the source has', () {
      expect(const VideoOptions().frameRateFor(video(frameRate: 25)), 25);
    });
  });

  group('target size', () {
    test('a target size becomes a bitrate that accounts for the audio', () {
      // 10 MB over 10 seconds: 8 Mbit of budget, less 128 kbit of audio.
      final int? bitrate = const VideoOptions(targetSizeMb: 10)
          .bitrateFor(video(seconds: 10));
      expect(bitrate, isNotNull);
      // 10 MB is 10 × 1024 × 1024 bytes, so the budget is 8388.6 kbit a
      // second, less the audio.
      expect(bitrate! / 1000, closeTo(8388.6 - 128, 2));
    });

    test('with the audio removed the whole budget is the picture', () {
      final int? bitrate = const VideoOptions(
        targetSizeMb: 10,
        audio: AudioOption.remove,
      ).bitrateFor(video(seconds: 10));
      expect(bitrate! / 1000, closeTo(8388.6, 2));
    });

    test('no target size leaves the preset alone', () {
      expect(const VideoOptions().bitrateFor(video()), isNull);
    });
  });

  group('audio', () {
    test('reduce asks for 64 kbit, remove asks for none', () {
      expect(const VideoOptions(audio: AudioOption.reduce).audioBitrate, 64000);
      expect(const VideoOptions(audio: AudioOption.remove).audioBitrate, 0);
      expect(const VideoOptions().audioBitrate, isNull);
    });
  });
}
