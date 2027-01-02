// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Quvlox Compressor';

  @override
  String get homeHeadline => 'Compress video or image';

  @override
  String get homeBody =>
      'Smaller files while keeping sharp detail in your photos and videos.';

  @override
  String get homeOfflineBadge => 'Works offline';

  @override
  String get homePrivacyNote => 'No files leave this device.';

  @override
  String get homeActionsLabel => 'Choose what to compress';

  @override
  String get navHome => 'Home';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeModeLabel => 'Theme';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get pickImageCta => 'Choose an image';

  @override
  String get pickImageHint => 'Shrink size with before & after preview';

  @override
  String get pickImageFormats => 'JPEG,PNG,WebP';

  @override
  String get pickingFile => 'Opening…';

  @override
  String get compressTitle => 'Compress image';

  @override
  String get resultTitle => 'Compression result';

  @override
  String get qualityLabel => 'Compression quality';

  @override
  String get qualityLowHint => 'Smaller file';

  @override
  String get qualityHighHint => 'Sharper detail';

  @override
  String get maxSizeLabel => 'Image dimensions';

  @override
  String get maxSizeHint =>
      'Changes pixel width and height, which also shrinks file size.';

  @override
  String get sizeOriginal => 'Original';

  @override
  String get formatLabel => 'Output format';

  @override
  String get formatHintJpeg => 'Smallest for photos (no transparency).';

  @override
  String get formatHintPng =>
      'Lossless with transparency support; usually larger.';

  @override
  String get formatHintWebp =>
      'Modern format with smaller size and sharp quality.';

  @override
  String get formatHintSame => 'Keeps the image in its original file format.';

  @override
  String get estimateLabel => 'Estimated size';

  @override
  String get estimateUnchanged =>
      'Already well compressed; may not shrink further.';

  @override
  String get upscaleHint =>
      'Presets larger than the original image are disabled.';

  @override
  String get compressAction => 'Compress it';

  @override
  String get compressing => 'Compressing image…';

  @override
  String get compressingHint =>
      'Optimizing quality and file size. This may take a moment.';

  @override
  String get compressCancel => 'Cancel';

  @override
  String resultSaved(String percent) {
    return 'Saved $percent';
  }

  @override
  String get beforeLabel => 'Before';

  @override
  String get afterLabel => 'After';

  @override
  String get compressAnother => 'Another image';

  @override
  String get failureUndecodable => 'That file is not an image we can read.';

  @override
  String get failureEmpty => 'That file is empty.';

  @override
  String get failureTooLarge => 'That file is too large.';

  @override
  String get failurePickUnreadable => 'We could not read that file.';

  @override
  String get saveAction => 'Save';

  @override
  String get shareAction => 'Share';

  @override
  String get savedLabel => 'Saved to gallery';

  @override
  String get savingFile => 'Saving…';

  @override
  String get saveFailedLabel => 'Could not save the file.';

  @override
  String get shareFailedLabel => 'Sharing is not available right now.';

  @override
  String get historyTitle => 'History';

  @override
  String get historyEmpty => 'Nothing compressed yet.';

  @override
  String get historyClear => 'Clear history';

  @override
  String get saveDeniedUseShare =>
      'We could not save to your photos because permission was refused. Try Share instead.';

  @override
  String get videoTitle => 'Compress video';

  @override
  String get videoPresetsTitle => 'Compression preset';

  @override
  String get videoPresetsHint =>
      'Choose the balance between file size and visual sharpness.';

  @override
  String get videoPresetHintOriginal =>
      'Keeps quality very close to the original video.';

  @override
  String get videoPresetHintHigh =>
      'Crisp quality with moderate size reduction.';

  @override
  String get videoPresetHintMedium => 'Best balance for everyday sharing.';

  @override
  String get videoPresetHintLow => 'Smallest file size with clear playback.';

  @override
  String get videoEstimateLabel => 'Estimated size';

  @override
  String get videoWorkingHint =>
      'Optimizing video quality and size. This may take a moment.';

  @override
  String get videoCodecHintH264 =>
      'Best compatibility across all devices and apps.';

  @override
  String get videoCodecHintH265 =>
      'Smaller files at similar quality (older devices may not play it).';

  @override
  String get videoResolutionHint =>
      'Frame pixel height; lower resolution reduces file size.';

  @override
  String get videoOptionsHint =>
      'Adjust resolution, aspect ratio, frame rate, codec, or audio.';

  @override
  String get presetOriginal => 'Original';

  @override
  String get presetHigh => 'High';

  @override
  String get presetMedium => 'Medium';

  @override
  String get presetLow => 'Small';

  @override
  String videoEstimate(String size) {
    return 'About $size';
  }

  @override
  String get videoCompressAction => 'Compress it';

  @override
  String get videoCancel => 'Cancel';

  @override
  String get videoProbing => 'Reading video details…';

  @override
  String get videoAnother => 'Another video';

  @override
  String get videoWorking => 'Compressing video…';

  @override
  String get videoFailureUnreadable => 'We could not read that video.';

  @override
  String get videoFailureUnsupported =>
      'That video\'s format is not supported on this device.';

  @override
  String get videoFailureEngineMissing =>
      'Video compression is not available on this platform yet.';

  @override
  String get videoFailureGeneric =>
      'Something went wrong and the video was not compressed.';

  @override
  String get removeAudioLabel => 'Remove the audio';

  @override
  String get pickVideoCta => 'Choose a video';

  @override
  String get pickVideoHint => 'Smaller size ready for sharing';

  @override
  String get pickVideoFormats => 'MP4';

  @override
  String get resultGrew => 'The new file came out bigger than the original';

  @override
  String get videoPlaybackUnavailable => 'We cannot play this video here.';

  @override
  String get videoComparisonHint => 'Tap either video to play or pause it.';

  @override
  String imageEstimate(Object size) {
    return 'About $size';
  }

  @override
  String imageEstimateAtMost(Object size) {
    return 'At most $size';
  }

  @override
  String get imageComparisonHint =>
      'Drag the handle to compare, pinch to zoom.';

  @override
  String get imagePngNote =>
      'PNG keeps every pixel, so its size depends on the picture.';

  @override
  String get videoOptionsTitle => 'Advanced options';

  @override
  String get videoResolutionLabel => 'Resolution';

  @override
  String get resolutionOriginal => 'Original';

  @override
  String get resolutionCustom => 'Custom';

  @override
  String get videoShapeLabel => 'Aspect ratio';

  @override
  String get shapeOriginal => 'Original';

  @override
  String get videoFitLabel => 'Frame fit';

  @override
  String get videoFitCrop => 'Crop edges';

  @override
  String get videoFitPad => 'Add black bars';

  @override
  String get videoFrameRateLabel => 'Frame rate (fps)';

  @override
  String get frameRateOriginal => 'Original';

  @override
  String get videoCodecLabel => 'Codec';

  @override
  String get videoAudioLabel => 'Audio';

  @override
  String get audioKeep => 'Keep';

  @override
  String get audioReduce => 'Lower quality';

  @override
  String get audioRemove => 'Remove';

  @override
  String get sizeCustom => 'Custom';

  @override
  String get sizeWidthLabel => 'Width (px)';

  @override
  String get sizeHeightLabel => 'Height (px)';

  @override
  String get sizeLockAspect => 'Lock aspect ratio';

  @override
  String get transparencyWarning =>
      'JPEG cannot keep transparency, so see-through parts become solid. Use PNG to keep them.';

  @override
  String get keepMetadataLabel => 'Keep photo metadata';

  @override
  String get keepMetadataHint =>
      'Turn off to strip location and camera details.';

  @override
  String get failureUnsupportedFormat =>
      'This format needs the device encoder, which is not available here. Choose JPEG or PNG.';

  @override
  String get formatSameAsOriginal => 'Same as original';

  @override
  String get videoFailureNotEnoughSpace =>
      'There is not enough room on the device for the result. Free some space and try again.';

  @override
  String get videoInterrupted =>
      'The compression stopped because the app went to the background. Start it again when you are back.';

  @override
  String get batchTitle => 'Compress a batch';

  @override
  String batchProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String batchCounts(String ok, String failed) {
    return '$ok done · $failed failed';
  }

  @override
  String batchSaved(String size) {
    return 'Saved $size';
  }

  @override
  String get batchItemFailed => 'Failed';

  @override
  String get batchItemWaiting => 'Waiting';

  @override
  String get batchItemRunning => 'Running';

  @override
  String get batchItemDone => 'Done';

  @override
  String get pickBatchCta => 'Compress a batch';

  @override
  String get pickBatchHint => 'Several images at once (images only)';

  @override
  String get splashTagline => 'Smaller files. Same sharp quality.';

  @override
  String get splashSkipHint => 'Tap to skip';
}
