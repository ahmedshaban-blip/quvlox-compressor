import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/image_resize/domain/entities/resize_options.dart';
import 'package:quvlox_compressor/features/image_resize/domain/entities/social_resize_preset.dart';

void main() {
  test('every platform exposes the requested immutable preset dimensions', () {
    final Map<SocialResizePlatform, List<(int, int)>> expected =
        <SocialResizePlatform, List<(int, int)>>{
          SocialResizePlatform.instagram: <(int, int)>[
            (1080, 1080),
            (1080, 1350),
            (1080, 1920),
          ],
          SocialResizePlatform.facebook: <(int, int)>[
            (1200, 630),
            (820, 312),
            (1080, 1920),
          ],
          SocialResizePlatform.x: <(int, int)>[(1200, 675), (1500, 500)],
          SocialResizePlatform.youtube: <(int, int)>[(1280, 720), (2560, 1440)],
          SocialResizePlatform.linkedIn: <(int, int)>[
            (1200, 627),
            (1584, 396),
            (400, 400),
          ],
        };

    for (final MapEntry<SocialResizePlatform, List<(int, int)>> entry
        in expected.entries) {
      final List<SocialResizePreset> presets = SocialResizePreset.forPlatform(
        entry.key,
      );
      expect(
        presets.map(
          (SocialResizePreset preset) => (preset.width, preset.height),
        ),
        entry.value,
        reason: '${entry.key} dimensions should match the product spec',
      );
      expect(presets, isNotEmpty);
      expect(
        presets.every(
          (SocialResizePreset preset) =>
              preset.width > 0 && preset.height > 0 && preset.aspectRatio > 0,
        ),
        isTrue,
      );
      expect(
        presets
            .map(
              (SocialResizePreset preset) => '${preset.width}x${preset.height}',
            )
            .toSet(),
        hasLength(presets.length),
        reason: '${entry.key} must not repeat a dimension pair',
      );
      expect(
        presets.every(
          (SocialResizePreset preset) => preset.platform == entry.key,
        ),
        isTrue,
      );
    }

    expect(
      SocialResizePreset.forPlatform(SocialResizePlatform.custom),
      isEmpty,
    );
    expect(SocialResizePreset.all, hasLength(13));
  });

  test('custom dimensions lock the source aspect ratio by default', () {
    const ResizeOptions options = ResizeOptions(
      targetWidth: 2,
      targetHeight: 1,
    );
    expect(options.lockAspect, isTrue);
  });
}
