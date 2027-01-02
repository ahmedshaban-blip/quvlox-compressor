import 'package:equatable/equatable.dart';

/// A supported social platform group for resize dimensions.
enum SocialResizePlatform { instagram, facebook, x, youtube, linkedIn, custom }

/// A named pixel size used by a social platform.
class SocialResizePreset extends Equatable {
  const SocialResizePreset({
    required this.platform,
    required this.label,
    required this.width,
    required this.height,
  });

  final SocialResizePlatform platform;
  final SocialResizePresetLabel label;
  final int width;
  final int height;

  double get aspectRatio => width / height;

  static const List<SocialResizePreset> instagram = <SocialResizePreset>[
    SocialResizePreset(
      platform: SocialResizePlatform.instagram,
      label: SocialResizePresetLabel.square,
      width: 1080,
      height: 1080,
    ),
    SocialResizePreset(
      platform: SocialResizePlatform.instagram,
      label: SocialResizePresetLabel.portrait,
      width: 1080,
      height: 1350,
    ),
    SocialResizePreset(
      platform: SocialResizePlatform.instagram,
      label: SocialResizePresetLabel.storyReels,
      width: 1080,
      height: 1920,
    ),
  ];

  static const List<SocialResizePreset> facebook = <SocialResizePreset>[
    SocialResizePreset(
      platform: SocialResizePlatform.facebook,
      label: SocialResizePresetLabel.post,
      width: 1200,
      height: 630,
    ),
    SocialResizePreset(
      platform: SocialResizePlatform.facebook,
      label: SocialResizePresetLabel.cover,
      width: 820,
      height: 312,
    ),
    SocialResizePreset(
      platform: SocialResizePlatform.facebook,
      label: SocialResizePresetLabel.story,
      width: 1080,
      height: 1920,
    ),
  ];

  static const List<SocialResizePreset> x = <SocialResizePreset>[
    SocialResizePreset(
      platform: SocialResizePlatform.x,
      label: SocialResizePresetLabel.post,
      width: 1200,
      height: 675,
    ),
    SocialResizePreset(
      platform: SocialResizePlatform.x,
      label: SocialResizePresetLabel.header,
      width: 1500,
      height: 500,
    ),
  ];

  static const List<SocialResizePreset> youtube = <SocialResizePreset>[
    SocialResizePreset(
      platform: SocialResizePlatform.youtube,
      label: SocialResizePresetLabel.thumbnail,
      width: 1280,
      height: 720,
    ),
    SocialResizePreset(
      platform: SocialResizePlatform.youtube,
      label: SocialResizePresetLabel.channelBanner,
      width: 2560,
      height: 1440,
    ),
  ];

  static const List<SocialResizePreset> linkedIn = <SocialResizePreset>[
    SocialResizePreset(
      platform: SocialResizePlatform.linkedIn,
      label: SocialResizePresetLabel.post,
      width: 1200,
      height: 627,
    ),
    SocialResizePreset(
      platform: SocialResizePlatform.linkedIn,
      label: SocialResizePresetLabel.banner,
      width: 1584,
      height: 396,
    ),
    SocialResizePreset(
      platform: SocialResizePlatform.linkedIn,
      label: SocialResizePresetLabel.profile,
      width: 400,
      height: 400,
    ),
  ];

  static const List<SocialResizePreset> all = <SocialResizePreset>[
    ...instagram,
    ...facebook,
    ...x,
    ...youtube,
    ...linkedIn,
  ];

  static List<SocialResizePreset> forPlatform(SocialResizePlatform platform) {
    return switch (platform) {
      SocialResizePlatform.instagram => instagram,
      SocialResizePlatform.facebook => facebook,
      SocialResizePlatform.x => x,
      SocialResizePlatform.youtube => youtube,
      SocialResizePlatform.linkedIn => linkedIn,
      SocialResizePlatform.custom => const <SocialResizePreset>[],
    };
  }

  @override
  List<Object?> get props => <Object?>[platform, label, width, height];
}

enum SocialResizePresetLabel {
  square,
  portrait,
  storyReels,
  post,
  cover,
  story,
  header,
  thumbnail,
  channelBanner,
  banner,
  profile,
}
