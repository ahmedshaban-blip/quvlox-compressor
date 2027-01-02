import 'package:equatable/equatable.dart';

/// Pure Dart default settings shared across compression features without
/// introducing cross-feature imports.
class DefaultImagePreferences extends Equatable {
  const DefaultImagePreferences({
    this.quality = 80,
    this.formatName = 'jpeg',
    this.maxDimension,
    this.keepMetadata = false,
  });

  static const List<String> allowedFormats = <String>[
    'jpeg',
    'png',
    'webp',
    'sameAsOriginal',
  ];

  static const List<int> allowedMaxDimensions = <int>[2560, 1920, 1080, 720];

  final int quality;
  final String formatName;
  final int? maxDimension;
  final bool keepMetadata;

  DefaultImagePreferences copyWith({
    int? quality,
    String? formatName,
    int? maxDimension,
    bool clearMaxDimension = false,
    bool? keepMetadata,
  }) {
    return DefaultImagePreferences(
      quality: quality ?? this.quality,
      formatName: formatName ?? this.formatName,
      maxDimension: clearMaxDimension
          ? null
          : (maxDimension ?? this.maxDimension),
      keepMetadata: keepMetadata ?? this.keepMetadata,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    quality,
    formatName,
    maxDimension,
    keepMetadata,
  ];
}

class DefaultVideoPreferences extends Equatable {
  const DefaultVideoPreferences({
    this.presetName = 'medium',
    this.codecName = 'h264',
    this.audioOptionName = 'keep',
    this.frameRateName = 'original',
  });

  static const List<String> allowedPresets = <String>[
    'original',
    'high',
    'medium',
    'low',
  ];

  static const List<String> allowedCodecs = <String>['h264', 'h265'];

  static const List<String> allowedAudioOptions = <String>[
    'keep',
    'reduce',
    'remove',
  ];

  static const List<String> allowedFrameRates = <String>[
    'original',
    'fps60',
    'fps30',
    'fps24',
  ];

  final String presetName;
  final String codecName;
  final String audioOptionName;
  final String frameRateName;

  DefaultVideoPreferences copyWith({
    String? presetName,
    String? codecName,
    String? audioOptionName,
    String? frameRateName,
  }) {
    return DefaultVideoPreferences(
      presetName: presetName ?? this.presetName,
      codecName: codecName ?? this.codecName,
      audioOptionName: audioOptionName ?? this.audioOptionName,
      frameRateName: frameRateName ?? this.frameRateName,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    presetName,
    codecName,
    audioOptionName,
    frameRateName,
  ];
}

class DefaultBatchPreferences extends Equatable {
  const DefaultBatchPreferences({
    this.continueOnError = true,
    this.applyDefaultImageSettings = true,
    this.cleanupTempFilesAfterSave = true,
  });

  final bool continueOnError;
  final bool applyDefaultImageSettings;
  final bool cleanupTempFilesAfterSave;

  DefaultBatchPreferences copyWith({
    bool? continueOnError,
    bool? applyDefaultImageSettings,
    bool? cleanupTempFilesAfterSave,
  }) {
    return DefaultBatchPreferences(
      continueOnError: continueOnError ?? this.continueOnError,
      applyDefaultImageSettings:
          applyDefaultImageSettings ?? this.applyDefaultImageSettings,
      cleanupTempFilesAfterSave:
          cleanupTempFilesAfterSave ?? this.cleanupTempFilesAfterSave,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    continueOnError,
    applyDefaultImageSettings,
    cleanupTempFilesAfterSave,
  ];
}

class CompressionDefaults extends Equatable {
  const CompressionDefaults({
    this.image = const DefaultImagePreferences(),
    this.video = const DefaultVideoPreferences(),
    this.batch = const DefaultBatchPreferences(),
    this.filenameSuffix = defaultFilenameSuffix,
  });

  static const String defaultFilenameSuffix = '_compressed';

  final DefaultImagePreferences image;
  final DefaultVideoPreferences video;
  final DefaultBatchPreferences batch;
  final String filenameSuffix;

  CompressionDefaults copyWith({
    DefaultImagePreferences? image,
    DefaultVideoPreferences? video,
    DefaultBatchPreferences? batch,
    String? filenameSuffix,
  }) {
    return CompressionDefaults(
      image: image ?? this.image,
      video: video ?? this.video,
      batch: batch ?? this.batch,
      filenameSuffix: filenameSuffix ?? this.filenameSuffix,
    );
  }

  @override
  List<Object?> get props => <Object?>[image, video, batch, filenameSuffix];
}

/// Read-only provider contract so other features can seed new sessions with
/// saved defaults without importing `features/settings/`.
abstract interface class CompressionDefaultsProvider {
  CompressionDefaults readCompressionDefaults();
}
