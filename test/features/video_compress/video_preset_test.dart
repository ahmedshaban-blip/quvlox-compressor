import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_compression_settings.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_info.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_preset.dart';

/// The preset maths is what the picker promises before anything runs, so it is
/// checked against real shapes: landscape, portrait, and a video that is
/// already smaller than the preset.
void main() {
  VideoInfo info({
    int width = 1920,
    int height = 1080,
    int seconds = 10,
    int? bitrate = 8000000,
    bool hasAudio = true,
  }) => VideoInfo(
    duration: Duration(seconds: seconds),
    width: width,
    height: height,
    bitrate: bitrate,
    hasAudio: hasAudio,
  );

  test('a landscape video is capped on its shorter side', () {
    // 720 means 720 lines high, so a 1920x1080 video becomes 1280x720: the
    // same reading as the size list on the screen.
    expect(VideoPreset.medium.targetSize(info()), (1280, 720));
    expect(VideoPreset.low.targetSize(info()), (854, 480));
    expect(VideoPreset.high.targetSize(info()), (1920, 1080));
  });

  test('a portrait video is capped on its shorter side too', () {
    final VideoInfo portrait = info(width: 1080, height: 1920);
    expect(VideoPreset.medium.targetSize(portrait), (720, 1280));
    expect(VideoPreset.low.targetSize(portrait), (480, 854));
  });

  test('a video already smaller than the preset is left alone', () {
    final VideoInfo small = info(width: 320, height: 240);
    expect(VideoPreset.high.targetSize(small), (320, 240));
    expect(VideoPreset.medium.targetSize(small), (320, 240));
  });

  test('the original preset keeps the source size and bitrate', () {
    final VideoInfo source = info(width: 3840, height: 2160, bitrate: 20000000);
    expect(VideoPreset.original.targetSize(source), (3840, 2160));
    expect(VideoPreset.original.targetBitrate(source), 20000000);
  });

  test('a preset with no source bitrate still has a number to work with', () {
    final VideoInfo noBitrate = info(bitrate: null);
    expect(VideoPreset.original.targetBitrate(noBitrate), 4000000);
    expect(VideoPreset.medium.targetBitrate(noBitrate), 2000000);
  });

  test('a preset never asks for more bits than the source has', () {
    final VideoInfo tight = info(bitrate: 500000);
    expect(VideoPreset.high.targetBitrate(tight), 500000);
    expect(VideoPreset.low.targetBitrate(tight), 500000);

    final VideoInfo rich = info(bitrate: 20000000);
    expect(VideoPreset.low.targetBitrate(rich), 900000);
  });

  test('the estimate adds the audio and matches the arithmetic', () {
    // 10 seconds at 2 Mbps video + 128 kbps audio = 2,660,000 bytes.
    expect(VideoPreset.medium.estimatedBytes(info()), 2660000);

    final VideoInfo silent = info(hasAudio: false);
    expect(VideoPreset.medium.estimatedBytes(silent), 2500000);
  });

  test('the estimate shrinks as the preset gets smaller', () {
    final VideoInfo source = info();
    expect(
      VideoPreset.low.estimatedBytes(source),
      lessThan(VideoPreset.medium.estimatedBytes(source)),
    );
    expect(
      VideoPreset.medium.estimatedBytes(source),
      lessThan(VideoPreset.high.estimatedBytes(source)),
    );
  });

  test('custom settings are marked custom, and clearing removes them', () {
    const VideoCompressionSettings custom = VideoCompressionSettings(
      customMaxDimension: 960,
    );
    expect(custom.isCustom, isTrue);
    expect(custom.copyWith(clearCustom: true).isCustom, isFalse);

    const VideoCompressionSettings plain = VideoCompressionSettings();
    expect(plain.isCustom, isFalse);
    expect(plain.preset, VideoPreset.medium);
    expect(plain.removeAudio, isFalse);
  });

  test('the audio can be dropped', () {
    const VideoCompressionSettings silent = VideoCompressionSettings(
      removeAudio: true,
    );
    expect(silent.removeAudio, isTrue);
    expect(silent.copyWith(removeAudio: false).removeAudio, isFalse);
  });
}
