import 'package:equatable/equatable.dart';

import 'video_options.dart';
import 'video_preset.dart';

/// What the user asked for: a preset, or their own target.
class VideoCompressionSettings extends Equatable {
  const VideoCompressionSettings({
    this.preset = VideoPreset.medium,
    this.customMaxDimension,
    this.customVideoBitrate,
    this.removeAudio = false,
    this.options = const VideoOptions(),
  }) : assert(
         customMaxDimension == null || customMaxDimension > 0,
         'a custom cap is positive',
       );

  final VideoPreset preset;

  /// Used instead of the preset's cap when set.
  final int? customMaxDimension;

  /// Used instead of the preset's bitrate when set.
  final int? customVideoBitrate;

  final bool removeAudio;

  /// The rest of the choices: resolution, shape, frame rate, codec, audio and
  /// a target size. They sit beside the preset rather than inside it, because
  /// a preset is a starting point and these are the edits to it.
  final VideoOptions options;

  bool get isCustom => customMaxDimension != null || customVideoBitrate != null;

  VideoCompressionSettings copyWith({
    VideoPreset? preset,
    int? customMaxDimension,
    int? customVideoBitrate,
    bool clearCustom = false,
    bool? removeAudio,
    VideoOptions? options,
  }) {
    return VideoCompressionSettings(
      preset: preset ?? this.preset,
      customMaxDimension: clearCustom
          ? null
          : (customMaxDimension ?? this.customMaxDimension),
      customVideoBitrate: clearCustom
          ? null
          : (customVideoBitrate ?? this.customVideoBitrate),
      removeAudio: removeAudio ?? this.removeAudio,
      options: options ?? this.options,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    preset,
    customMaxDimension,
    customVideoBitrate,
    removeAudio,
    options,
  ];
}
