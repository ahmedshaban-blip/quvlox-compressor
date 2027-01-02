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
  String get historyEmptyTitle => 'No compressions yet';

  @override
  String get historyEmptyBody =>
      'Compressed images and videos will appear here with size comparisons and space saved.';

  @override
  String get historyEmptyCta => 'Start compressing';

  @override
  String get historyClear => 'Clear history';

  @override
  String get historyClearDialogTitle => 'Clear compression history?';

  @override
  String get historyClearDialogBody =>
      'Only the history list will be removed. Your saved photos and videos stay untouched.';

  @override
  String get historyClearConfirm => 'Clear all';

  @override
  String get historyErrorTitle => 'Could not load history';

  @override
  String get historyErrorBody =>
      'Something went wrong while reading saved history on this device.';

  @override
  String get historyRetry => 'Try again';

  @override
  String get historySummarySaved => 'Total space saved';

  @override
  String get historySummaryAdded => 'Net size increase';

  @override
  String get historySummaryBalanced => 'Net size change';

  @override
  String historySummaryFiles(int count) {
    return '$count files';
  }

  @override
  String get historySummarySingleFile => '1 file';

  @override
  String historySavedPercent(String percent) {
    return 'Saved $percent';
  }

  @override
  String historyGrewPercent(String percent) {
    return 'Larger $percent';
  }

  @override
  String get historySameSize => 'Same size';

  @override
  String get historyToday => 'Today';

  @override
  String get historyYesterday => 'Yesterday';

  @override
  String get historyDetailsTitle => 'Compression details';

  @override
  String get historyOriginalSize => 'Original size';

  @override
  String get historyResultSize => 'Compressed size';

  @override
  String get historyDimensions => 'Dimensions';

  @override
  String get historyDate => 'Compressed on';

  @override
  String get historySpaceSaved => 'Space saved';

  @override
  String get historySpaceAdded => 'Size increase';

  @override
  String get historyClose => 'Close';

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

  @override
  String get settingsSectionAppearance => 'Appearance & language';

  @override
  String get settingsSectionImageDefaults => 'Image compression defaults';

  @override
  String get settingsSectionVideoDefaults => 'Video compression defaults';

  @override
  String get settingsSectionBatchDefaults => 'Batch compression';

  @override
  String get settingsSectionStoragePrivacy => 'Storage, naming & privacy';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsDefaultsNote =>
      'These values seed each new compression session. Changes inside a session never overwrite global defaults.';

  @override
  String get settingsImageQualityDefault => 'Default quality';

  @override
  String get settingsImageFormatDefault => 'Default format';

  @override
  String get settingsImageMaxDimensionDefault => 'Max dimension cap';

  @override
  String get settingsImagePngQualityNote =>
      'Quality is remembered for JPEG/WebP and ignored for lossless PNG.';

  @override
  String get settingsVideoPresetDefault => 'Default preset';

  @override
  String get settingsVideoCodecDefault => 'Default codec';

  @override
  String get settingsVideoCodecH265Note =>
      'H.265 encoding availability depends on your device.';

  @override
  String get settingsVideoAudioDefault => 'Default audio handling';

  @override
  String get settingsVideoFrameRateDefault => 'Default frame rate';

  @override
  String get settingsBatchContinueOnError => 'Continue on error';

  @override
  String get settingsBatchContinueOnErrorHint =>
      'Skip a failing image and keep processing the rest of the batch.';

  @override
  String get settingsBatchApplyDefaults => 'Apply default image settings';

  @override
  String get settingsBatchApplyDefaultsHint =>
      'New batches start with the default quality, format, and size cap saved here.';

  @override
  String get settingsBatchCleanupTemp =>
      'Clean up temporary files after saving';

  @override
  String get settingsBatchCleanupTempHint =>
      'Remove intermediate files once a batch finishes saving.';

  @override
  String get settingsFilenameSuffixLabel => 'Output filename suffix';

  @override
  String get settingsFilenameSuffixHint =>
      'Inserted before the extension, e.g. photo_compressed.jpg';

  @override
  String get settingsFilenameSuffixInvalid =>
      'Use 1–24 characters without: / \\ : * ? \" < > |';

  @override
  String get settingsCacheSizeLabel => 'Temporary cache size';

  @override
  String get settingsClearCacheAction => 'Clear cache';

  @override
  String get settingsCacheCleared => 'Temporary cache cleared.';

  @override
  String get settingsCacheAlreadyEmpty => 'Temporary cache is already empty.';

  @override
  String get settingsClearHistoryAction => 'Clear history';

  @override
  String get settingsClearHistoryTitle => 'Clear compression history?';

  @override
  String get settingsClearHistoryBody =>
      'Only the history list will be removed. Saved photos and videos in your gallery stay untouched.';

  @override
  String get settingsHistoryCleared => 'History cleared.';

  @override
  String get settingsHistoryAlreadyEmpty => 'History is already empty.';

  @override
  String get settingsResetAllAction => 'Reset all settings';

  @override
  String get settingsResetAllTitle => 'Reset all settings?';

  @override
  String get settingsResetAllBody =>
      'Language, theme, compression defaults, and filename suffix revert to defaults. History and saved media stay untouched.';

  @override
  String get settingsResetAllDone => 'Settings reset to defaults.';

  @override
  String get settingsStorageError =>
      'Could not complete that action right now.';

  @override
  String get settingsConfirmAction => 'Confirm';

  @override
  String get settingsCancelAction => 'Cancel';

  @override
  String get settingsSaveSuffixAction => 'Save';

  @override
  String get settingsVersionLabel => 'App version';

  @override
  String get settingsVersionUnavailable => 'Unavailable';

  @override
  String get settingsOfflineTitle => '100% on-device processing';

  @override
  String get settingsOfflineBody =>
      'All image and video compression runs locally on your device. No accounts, no servers, no uploads.';

  @override
  String get settingsPrivacyPolicyLabel => 'Privacy policy';

  @override
  String get settingsLicensesLabel => 'Open-source licenses';

  @override
  String get privacyPolicyTitle => 'Privacy policy';

  @override
  String get privacyPolicySectionLocalTitle => 'Processed on your device only';

  @override
  String get privacyPolicySectionLocalBody =>
      'Quvlox Compressor works completely offline. Your photos, videos, and usage data are never sent to any external server.';

  @override
  String get privacyPolicySectionMetadataTitle => 'Metadata protection';

  @override
  String get privacyPolicySectionMetadataBody =>
      'Keeping photo metadata (such as GPS location and camera details) is off by default to protect your privacy.';

  @override
  String get privacyPolicySectionStorageTitle => 'Local storage & full control';

  @override
  String get privacyPolicySectionStorageBody =>
      'Preferences and compression history stay strictly on your device. You can clear cache, clear history, or reset settings anytime from Settings.';

  @override
  String get privacyPolicySectionPermissionsTitle => 'Permissions';

  @override
  String get privacyPolicySectionPermissionsBody =>
      'The app requests permission only to save photos and videos to your gallery, and never reads your full library.';

  @override
  String get privacyPolicyHeroTitle => 'Private by design — 100% offline';

  @override
  String get privacyPolicyHeroBody =>
      'Every compression runs locally on your device. No accounts, no servers, no uploads.';

  @override
  String get privacyPolicyFooter =>
      'Local-only policy · Zero analytics or tracking';

  @override
  String settingsDimensionCap(int size) {
    return '$size px';
  }

  @override
  String get batchItemCancelled => 'Cancelled';

  @override
  String get batchCancelling => 'Stopping after current image…';

  @override
  String get batchCancelledTitle => 'Batch cancelled';

  @override
  String batchCountsWithCancelled(String ok, String failed, String cancelled) {
    return '$ok done · $failed failed · $cancelled cancelled';
  }

  @override
  String get batchSaveAllAction => 'Save all';

  @override
  String batchSaveAllCount(String count) {
    return 'Save all ($count)';
  }

  @override
  String batchSavingAllProgress(String current, String total) {
    return 'Saving $current of $total…';
  }

  @override
  String batchSaveAllDone(String saved, String failed) {
    return 'Saved $saved · $failed failed';
  }

  @override
  String get batchAllAlreadySaved => 'All completed images are already saved.';

  @override
  String get batchItemSaved => 'Saved';

  @override
  String get batchCompareHint =>
      'Tap a completed image to compare before & after';

  @override
  String get batchCompareTitle => 'Before & after';

  @override
  String get batchCompareAction => 'Compare';

  @override
  String get batchNoCompletedToSave => 'No completed images to save.';

  @override
  String get resizeTitle => 'Resize image';

  @override
  String get resizeHomeCta => 'Resize an image';

  @override
  String get resizeHomeHint => 'Social presets or a custom size';

  @override
  String get resizePlatformInstagram => 'Instagram';

  @override
  String get resizePlatformFacebook => 'Facebook';

  @override
  String get resizePlatformX => 'X';

  @override
  String get resizePlatformYouTube => 'YouTube';

  @override
  String get resizePlatformLinkedIn => 'LinkedIn';

  @override
  String get resizePlatformCustom => 'Custom';

  @override
  String get resizePresetSquare => 'Square';

  @override
  String get resizePresetPortrait => 'Portrait';

  @override
  String get resizePresetStoryReels => 'Story / Reels';

  @override
  String get resizePresetPost => 'Post';

  @override
  String get resizePresetCover => 'Cover';

  @override
  String get resizePresetStory => 'Story';

  @override
  String get resizePresetHeader => 'Header';

  @override
  String get resizePresetThumbnail => 'Thumbnail';

  @override
  String get resizePresetChannelBanner => 'Channel banner';

  @override
  String get resizePresetBanner => 'Banner';

  @override
  String get resizePresetProfile => 'Profile';

  @override
  String get resizeFitCrop => 'Crop';

  @override
  String get resizeFitPad => 'Pad';

  @override
  String get resizeFitStretch => 'Stretch';

  @override
  String get resizeBackgroundWhite => 'White';

  @override
  String get resizeBackgroundBlack => 'Black';

  @override
  String get resizeBackgroundTransparent => 'Transparent';

  @override
  String get resizeWidth => 'Width';

  @override
  String get resizeHeight => 'Height';

  @override
  String get resizeLockAspect => 'Lock aspect ratio';

  @override
  String get resizeKeepMetadata => 'Keep photo metadata';

  @override
  String get resizeOutputFormat => 'Output format';

  @override
  String get resizeFormatJpeg => 'JPEG';

  @override
  String get resizeFormatPng => 'PNG';

  @override
  String get resizeFormatWebp => 'WebP';

  @override
  String get resizeFormatSameAsOriginal => 'Same as original';

  @override
  String get resizeQuality => 'Quality';

  @override
  String get resizeAllowUpscale => 'Allow upscaling';

  @override
  String get resizeUpscaleWarning =>
      'The target is larger than the source. Output will be clamped unless upscaling is allowed.';

  @override
  String get resizeClampAction => 'Use the largest size without upscaling';

  @override
  String get resizeAllowUpscaleAction => 'Allow upscaling';

  @override
  String get resizeRunAction => 'Resize image';

  @override
  String get resizeProgress => 'Resizing image…';

  @override
  String get resizePreview => 'Preview';

  @override
  String get resizeFailureEmpty => 'The image file is empty.';

  @override
  String get resizeFailureTooLarge =>
      'The image is larger than the supported limit.';

  @override
  String get resizeFailureUndecodable =>
      'That file is not an image we can read.';

  @override
  String get resizeFailureInvalidDimensions =>
      'Enter a valid width and height greater than zero.';

  @override
  String get resizeFailureUnsupportedFormat =>
      'That output format is not supported by this device.';
}
