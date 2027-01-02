import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// The application name, shown in the app bar and on the launcher
  ///
  /// In en, this message translates to:
  /// **'Quvlox Compressor'**
  String get appTitle;

  /// The one line that says what the home screen is for
  ///
  /// In en, this message translates to:
  /// **'Compress video or image'**
  String get homeHeadline;

  /// The promise under the headline
  ///
  /// In en, this message translates to:
  /// **'Smaller files while keeping sharp detail in your photos and videos.'**
  String get homeBody;

  /// Short pill badge confirming offline on-device processing
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get homeOfflineBadge;

  /// Quiet footer privacy reminder
  ///
  /// In en, this message translates to:
  /// **'No files leave this device.'**
  String get homePrivacyNote;

  /// Section title above the picker cards
  ///
  /// In en, this message translates to:
  /// **'Choose what to compress'**
  String get homeActionsLabel;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeModeLabel;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// The button that opens the system picker
  ///
  /// In en, this message translates to:
  /// **'Choose an image'**
  String get pickImageCta;

  /// Supporting subtitle inside the image action card
  ///
  /// In en, this message translates to:
  /// **'Shrink size with before & after preview'**
  String get pickImageHint;

  /// Supported image formats chip label
  ///
  /// In en, this message translates to:
  /// **'JPEG,PNG,WebP'**
  String get pickImageFormats;

  /// Shown on the button while the picker is opening
  ///
  /// In en, this message translates to:
  /// **'Opening…'**
  String get pickingFile;

  /// Title of the compress screen
  ///
  /// In en, this message translates to:
  /// **'Compress image'**
  String get compressTitle;

  /// AppBar title when showing the compression result
  ///
  /// In en, this message translates to:
  /// **'Compression result'**
  String get resultTitle;

  /// Label over the quality control
  ///
  /// In en, this message translates to:
  /// **'Compression quality'**
  String get qualityLabel;

  /// Left cue under the quality slider
  ///
  /// In en, this message translates to:
  /// **'Smaller file'**
  String get qualityLowHint;

  /// Right cue under the quality slider
  ///
  /// In en, this message translates to:
  /// **'Sharper detail'**
  String get qualityHighHint;

  /// Label over the largest-side control
  ///
  /// In en, this message translates to:
  /// **'Image dimensions'**
  String get maxSizeLabel;

  /// Explains what the size control changes
  ///
  /// In en, this message translates to:
  /// **'Changes pixel width and height, which also shrinks file size.'**
  String get maxSizeHint;

  /// The choice that keeps the original pixel size
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get sizeOriginal;

  /// Label over the output format control
  ///
  /// In en, this message translates to:
  /// **'Output format'**
  String get formatLabel;

  /// One-line hint for JPEG format
  ///
  /// In en, this message translates to:
  /// **'Smallest for photos (no transparency).'**
  String get formatHintJpeg;

  /// One-line hint for PNG format
  ///
  /// In en, this message translates to:
  /// **'Lossless with transparency support; usually larger.'**
  String get formatHintPng;

  /// One-line hint for WebP format
  ///
  /// In en, this message translates to:
  /// **'Modern format with smaller size and sharp quality.'**
  String get formatHintWebp;

  /// One-line hint for Same as original format
  ///
  /// In en, this message translates to:
  /// **'Keeps the image in its original file format.'**
  String get formatHintSame;

  /// Short label above or beside the output size estimate
  ///
  /// In en, this message translates to:
  /// **'Estimated size'**
  String get estimateLabel;

  /// Note shown when the estimated size equals or exceeds original
  ///
  /// In en, this message translates to:
  /// **'Already well compressed; may not shrink further.'**
  String get estimateUnchanged;

  /// Short note when dimension presets exceed the source size
  ///
  /// In en, this message translates to:
  /// **'Presets larger than the original image are disabled.'**
  String get upscaleHint;

  /// The button that starts compressing
  ///
  /// In en, this message translates to:
  /// **'Compress it'**
  String get compressAction;

  /// Shown while the engine is working
  ///
  /// In en, this message translates to:
  /// **'Compressing image…'**
  String get compressing;

  /// Calm supporting text below the compressing headline
  ///
  /// In en, this message translates to:
  /// **'Optimizing quality and file size. This may take a moment.'**
  String get compressingHint;

  /// Secondary button to cancel or leave the compressing state
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get compressCancel;

  /// How much of the file is gone, as a percentage
  ///
  /// In en, this message translates to:
  /// **'Saved {percent}'**
  String resultSaved(String percent);

  /// Label for the original file size
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get beforeLabel;

  /// Label for the new file size
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get afterLabel;

  /// Button that returns to picking a file
  ///
  /// In en, this message translates to:
  /// **'Another image'**
  String get compressAnother;

  /// The file could not be decoded
  ///
  /// In en, this message translates to:
  /// **'That file is not an image we can read.'**
  String get failureUndecodable;

  /// The file had no bytes
  ///
  /// In en, this message translates to:
  /// **'That file is empty.'**
  String get failureEmpty;

  /// The file was larger than the app accepts
  ///
  /// In en, this message translates to:
  /// **'That file is too large.'**
  String get failureTooLarge;

  /// The picked file could not be read
  ///
  /// In en, this message translates to:
  /// **'We could not read that file.'**
  String get failurePickUnreadable;

  /// Button that opens the save dialog
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// Button that opens the share sheet
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareAction;

  /// Confirmation after a file was saved
  ///
  /// In en, this message translates to:
  /// **'Saved to gallery'**
  String get savedLabel;

  /// Shown while a file is being written
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get savingFile;

  /// The file could not be saved
  ///
  /// In en, this message translates to:
  /// **'Could not save the file.'**
  String get saveFailedLabel;

  /// The share sheet was unavailable or failed
  ///
  /// In en, this message translates to:
  /// **'Sharing is not available right now.'**
  String get shareFailedLabel;

  /// Title of the history screen
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// Shown when nothing has been compressed yet
  ///
  /// In en, this message translates to:
  /// **'Nothing compressed yet.'**
  String get historyEmpty;

  /// Headline of the empty history state
  ///
  /// In en, this message translates to:
  /// **'No compressions yet'**
  String get historyEmptyTitle;

  /// Supporting copy under the empty history headline
  ///
  /// In en, this message translates to:
  /// **'Compressed images and videos will appear here with size comparisons and space saved.'**
  String get historyEmptyBody;

  /// Primary action button in the empty history state
  ///
  /// In en, this message translates to:
  /// **'Start compressing'**
  String get historyEmptyCta;

  /// Button that empties the history
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get historyClear;

  /// Title of the confirmation dialog before clearing history
  ///
  /// In en, this message translates to:
  /// **'Clear compression history?'**
  String get historyClearDialogTitle;

  /// Body of the confirmation dialog before clearing history
  ///
  /// In en, this message translates to:
  /// **'Only the history list will be removed. Your saved photos and videos stay untouched.'**
  String get historyClearDialogBody;

  /// Destructive confirm button in the clear history dialog
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get historyClearConfirm;

  /// Headline when loading history fails
  ///
  /// In en, this message translates to:
  /// **'Could not load history'**
  String get historyErrorTitle;

  /// Body text when loading history fails
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while reading saved history on this device.'**
  String get historyErrorBody;

  /// Retry button on the history error state
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get historyRetry;

  /// Label above net saved bytes in the history summary card
  ///
  /// In en, this message translates to:
  /// **'Total space saved'**
  String get historySummarySaved;

  /// Label above net added bytes when outputs grew overall
  ///
  /// In en, this message translates to:
  /// **'Net size increase'**
  String get historySummaryAdded;

  /// Label when total saved bytes equals zero
  ///
  /// In en, this message translates to:
  /// **'Net size change'**
  String get historySummaryBalanced;

  /// File count badge in the history summary card
  ///
  /// In en, this message translates to:
  /// **'{count} files'**
  String historySummaryFiles(int count);

  /// Single file count badge in the history summary card
  ///
  /// In en, this message translates to:
  /// **'1 file'**
  String get historySummarySingleFile;

  /// Positive savings percentage badge
  ///
  /// In en, this message translates to:
  /// **'Saved {percent}'**
  String historySavedPercent(String percent);

  /// Warning badge when compressed file became larger
  ///
  /// In en, this message translates to:
  /// **'Larger {percent}'**
  String historyGrewPercent(String percent);

  /// Badge when output file size equals input file size
  ///
  /// In en, this message translates to:
  /// **'Same size'**
  String get historySameSize;

  /// Relative date label for today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get historyToday;

  /// Relative date label for yesterday
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get historyYesterday;

  /// Title of the bottom sheet showing one history entry
  ///
  /// In en, this message translates to:
  /// **'Compression details'**
  String get historyDetailsTitle;

  /// Detail sheet row label for original size
  ///
  /// In en, this message translates to:
  /// **'Original size'**
  String get historyOriginalSize;

  /// Detail sheet row label for result size
  ///
  /// In en, this message translates to:
  /// **'Compressed size'**
  String get historyResultSize;

  /// Detail sheet row label for image/video dimensions
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get historyDimensions;

  /// Detail sheet row label for date
  ///
  /// In en, this message translates to:
  /// **'Compressed on'**
  String get historyDate;

  /// Detail sheet highlight label when file shrank
  ///
  /// In en, this message translates to:
  /// **'Space saved'**
  String get historySpaceSaved;

  /// Detail sheet highlight label when file grew
  ///
  /// In en, this message translates to:
  /// **'Size increase'**
  String get historySpaceAdded;

  /// Button to dismiss the history detail sheet
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get historyClose;

  /// Shown when the gallery permission was refused; it must offer Share
  ///
  /// In en, this message translates to:
  /// **'We could not save to your photos because permission was refused. Try Share instead.'**
  String get saveDeniedUseShare;

  /// Title of the video screen
  ///
  /// In en, this message translates to:
  /// **'Compress video'**
  String get videoTitle;

  /// Section title above the four video quality presets
  ///
  /// In en, this message translates to:
  /// **'Compression preset'**
  String get videoPresetsTitle;

  /// Short subtitle explaining video presets
  ///
  /// In en, this message translates to:
  /// **'Choose the balance between file size and visual sharpness.'**
  String get videoPresetsHint;

  /// No description provided for @videoPresetHintOriginal.
  ///
  /// In en, this message translates to:
  /// **'Keeps quality very close to the original video.'**
  String get videoPresetHintOriginal;

  /// No description provided for @videoPresetHintHigh.
  ///
  /// In en, this message translates to:
  /// **'Crisp quality with moderate size reduction.'**
  String get videoPresetHintHigh;

  /// No description provided for @videoPresetHintMedium.
  ///
  /// In en, this message translates to:
  /// **'Best balance for everyday sharing.'**
  String get videoPresetHintMedium;

  /// No description provided for @videoPresetHintLow.
  ///
  /// In en, this message translates to:
  /// **'Smallest file size with clear playback.'**
  String get videoPresetHintLow;

  /// No description provided for @videoEstimateLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated size'**
  String get videoEstimateLabel;

  /// No description provided for @videoWorkingHint.
  ///
  /// In en, this message translates to:
  /// **'Optimizing video quality and size. This may take a moment.'**
  String get videoWorkingHint;

  /// No description provided for @videoCodecHintH264.
  ///
  /// In en, this message translates to:
  /// **'Best compatibility across all devices and apps.'**
  String get videoCodecHintH264;

  /// No description provided for @videoCodecHintH265.
  ///
  /// In en, this message translates to:
  /// **'Smaller files at similar quality (older devices may not play it).'**
  String get videoCodecHintH265;

  /// No description provided for @videoResolutionHint.
  ///
  /// In en, this message translates to:
  /// **'Frame pixel height; lower resolution reduces file size.'**
  String get videoResolutionHint;

  /// No description provided for @videoOptionsHint.
  ///
  /// In en, this message translates to:
  /// **'Adjust resolution, aspect ratio, frame rate, codec, or audio.'**
  String get videoOptionsHint;

  /// Preset that keeps the original size
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get presetOriginal;

  /// The large preset
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get presetHigh;

  /// The middle preset
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get presetMedium;

  /// The smallest preset
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get presetLow;

  /// The estimated result size under the presets
  ///
  /// In en, this message translates to:
  /// **'About {size}'**
  String videoEstimate(String size);

  /// Button that starts compressing the video
  ///
  /// In en, this message translates to:
  /// **'Compress it'**
  String get videoCompressAction;

  /// Button that stops a running compression
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get videoCancel;

  /// Shown while the file is being read
  ///
  /// In en, this message translates to:
  /// **'Reading video details…'**
  String get videoProbing;

  /// Button that returns to picking a video
  ///
  /// In en, this message translates to:
  /// **'Another video'**
  String get videoAnother;

  /// Shown while the engine works
  ///
  /// In en, this message translates to:
  /// **'Compressing video…'**
  String get videoWorking;

  /// The video could not be read
  ///
  /// In en, this message translates to:
  /// **'We could not read that video.'**
  String get videoFailureUnreadable;

  /// The device cannot handle that format
  ///
  /// In en, this message translates to:
  /// **'That video\'s format is not supported on this device.'**
  String get videoFailureUnsupported;

  /// No engine on this platform yet
  ///
  /// In en, this message translates to:
  /// **'Video compression is not available on this platform yet.'**
  String get videoFailureEngineMissing;

  /// An unexpected compression failure
  ///
  /// In en, this message translates to:
  /// **'Something went wrong and the video was not compressed.'**
  String get videoFailureGeneric;

  /// Switch that drops the audio track
  ///
  /// In en, this message translates to:
  /// **'Remove the audio'**
  String get removeAudioLabel;

  /// The button that opens the system picker for videos
  ///
  /// In en, this message translates to:
  /// **'Choose a video'**
  String get pickVideoCta;

  /// Supporting subtitle inside the video action card
  ///
  /// In en, this message translates to:
  /// **'Smaller size ready for sharing'**
  String get pickVideoHint;

  /// Supported video formats chip label
  ///
  /// In en, this message translates to:
  /// **'MP4'**
  String get pickVideoFormats;

  /// Shown when the compression produced a bigger file, instead of a negative percentage
  ///
  /// In en, this message translates to:
  /// **'The new file came out bigger than the original'**
  String get resultGrew;

  /// Shown when the platform cannot open the video for playback
  ///
  /// In en, this message translates to:
  /// **'We cannot play this video here.'**
  String get videoPlaybackUnavailable;

  /// Explains how the comparison players work
  ///
  /// In en, this message translates to:
  /// **'Tap either video to play or pause it.'**
  String get videoComparisonHint;

  /// No description provided for @imageEstimate.
  ///
  /// In en, this message translates to:
  /// **'About {size}'**
  String imageEstimate(Object size);

  /// No description provided for @imageEstimateAtMost.
  ///
  /// In en, this message translates to:
  /// **'At most {size}'**
  String imageEstimateAtMost(Object size);

  /// No description provided for @imageComparisonHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the handle to compare, pinch to zoom.'**
  String get imageComparisonHint;

  /// No description provided for @imagePngNote.
  ///
  /// In en, this message translates to:
  /// **'PNG keeps every pixel, so its size depends on the picture.'**
  String get imagePngNote;

  /// No description provided for @videoOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced options'**
  String get videoOptionsTitle;

  /// No description provided for @videoResolutionLabel.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get videoResolutionLabel;

  /// No description provided for @resolutionOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get resolutionOriginal;

  /// No description provided for @resolutionCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get resolutionCustom;

  /// No description provided for @videoShapeLabel.
  ///
  /// In en, this message translates to:
  /// **'Aspect ratio'**
  String get videoShapeLabel;

  /// No description provided for @shapeOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get shapeOriginal;

  /// No description provided for @videoFitLabel.
  ///
  /// In en, this message translates to:
  /// **'Frame fit'**
  String get videoFitLabel;

  /// No description provided for @videoFitCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop edges'**
  String get videoFitCrop;

  /// No description provided for @videoFitPad.
  ///
  /// In en, this message translates to:
  /// **'Add black bars'**
  String get videoFitPad;

  /// No description provided for @videoFrameRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Frame rate (fps)'**
  String get videoFrameRateLabel;

  /// No description provided for @frameRateOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get frameRateOriginal;

  /// No description provided for @videoCodecLabel.
  ///
  /// In en, this message translates to:
  /// **'Codec'**
  String get videoCodecLabel;

  /// No description provided for @videoAudioLabel.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get videoAudioLabel;

  /// No description provided for @audioKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get audioKeep;

  /// No description provided for @audioReduce.
  ///
  /// In en, this message translates to:
  /// **'Lower quality'**
  String get audioReduce;

  /// No description provided for @audioRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get audioRemove;

  /// No description provided for @sizeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get sizeCustom;

  /// No description provided for @sizeWidthLabel.
  ///
  /// In en, this message translates to:
  /// **'Width (px)'**
  String get sizeWidthLabel;

  /// No description provided for @sizeHeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height (px)'**
  String get sizeHeightLabel;

  /// No description provided for @sizeLockAspect.
  ///
  /// In en, this message translates to:
  /// **'Lock aspect ratio'**
  String get sizeLockAspect;

  /// No description provided for @transparencyWarning.
  ///
  /// In en, this message translates to:
  /// **'JPEG cannot keep transparency, so see-through parts become solid. Use PNG to keep them.'**
  String get transparencyWarning;

  /// No description provided for @keepMetadataLabel.
  ///
  /// In en, this message translates to:
  /// **'Keep photo metadata'**
  String get keepMetadataLabel;

  /// No description provided for @keepMetadataHint.
  ///
  /// In en, this message translates to:
  /// **'Turn off to strip location and camera details.'**
  String get keepMetadataHint;

  /// No description provided for @failureUnsupportedFormat.
  ///
  /// In en, this message translates to:
  /// **'This format needs the device encoder, which is not available here. Choose JPEG or PNG.'**
  String get failureUnsupportedFormat;

  /// No description provided for @formatSameAsOriginal.
  ///
  /// In en, this message translates to:
  /// **'Same as original'**
  String get formatSameAsOriginal;

  /// No description provided for @videoFailureNotEnoughSpace.
  ///
  /// In en, this message translates to:
  /// **'There is not enough room on the device for the result. Free some space and try again.'**
  String get videoFailureNotEnoughSpace;

  /// No description provided for @videoInterrupted.
  ///
  /// In en, this message translates to:
  /// **'The compression stopped because the app went to the background. Start it again when you are back.'**
  String get videoInterrupted;

  /// Title of the batch screen
  ///
  /// In en, this message translates to:
  /// **'Compress a batch'**
  String get batchTitle;

  /// How many files of the queue are finished
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String batchProgress(int done, int total);

  /// How many succeeded and how many failed
  ///
  /// In en, this message translates to:
  /// **'{ok} done · {failed} failed'**
  String batchCounts(String ok, String failed);

  /// How much the whole queue saved
  ///
  /// In en, this message translates to:
  /// **'Saved {size}'**
  String batchSaved(String size);

  /// One file in the queue failed
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get batchItemFailed;

  /// One file in the queue has not started
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get batchItemWaiting;

  /// One file in the queue is being worked on
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get batchItemRunning;

  /// One file in the queue is finished
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get batchItemDone;

  /// The button that opens the picker for a batch of images
  ///
  /// In en, this message translates to:
  /// **'Compress a batch'**
  String get pickBatchCta;

  /// Clarifying subtitle explaining batch mode is images only
  ///
  /// In en, this message translates to:
  /// **'Several images at once (images only)'**
  String get pickBatchHint;

  /// Short promise shown under the wordmark on the splash screen
  ///
  /// In en, this message translates to:
  /// **'Smaller files. Same sharp quality.'**
  String get splashTagline;

  /// Screen reader hint announcing the splash can be skipped by tapping
  ///
  /// In en, this message translates to:
  /// **'Tap to skip'**
  String get splashSkipHint;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance & language'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsSectionImageDefaults.
  ///
  /// In en, this message translates to:
  /// **'Image compression defaults'**
  String get settingsSectionImageDefaults;

  /// No description provided for @settingsSectionVideoDefaults.
  ///
  /// In en, this message translates to:
  /// **'Video compression defaults'**
  String get settingsSectionVideoDefaults;

  /// No description provided for @settingsSectionBatchDefaults.
  ///
  /// In en, this message translates to:
  /// **'Batch compression'**
  String get settingsSectionBatchDefaults;

  /// No description provided for @settingsSectionStoragePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Storage, naming & privacy'**
  String get settingsSectionStoragePrivacy;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// No description provided for @settingsDefaultsNote.
  ///
  /// In en, this message translates to:
  /// **'These values seed each new compression session. Changes inside a session never overwrite global defaults.'**
  String get settingsDefaultsNote;

  /// No description provided for @settingsImageQualityDefault.
  ///
  /// In en, this message translates to:
  /// **'Default quality'**
  String get settingsImageQualityDefault;

  /// No description provided for @settingsImageFormatDefault.
  ///
  /// In en, this message translates to:
  /// **'Default format'**
  String get settingsImageFormatDefault;

  /// No description provided for @settingsImageMaxDimensionDefault.
  ///
  /// In en, this message translates to:
  /// **'Max dimension cap'**
  String get settingsImageMaxDimensionDefault;

  /// No description provided for @settingsImagePngQualityNote.
  ///
  /// In en, this message translates to:
  /// **'Quality is remembered for JPEG/WebP and ignored for lossless PNG.'**
  String get settingsImagePngQualityNote;

  /// No description provided for @settingsVideoPresetDefault.
  ///
  /// In en, this message translates to:
  /// **'Default preset'**
  String get settingsVideoPresetDefault;

  /// No description provided for @settingsVideoCodecDefault.
  ///
  /// In en, this message translates to:
  /// **'Default codec'**
  String get settingsVideoCodecDefault;

  /// No description provided for @settingsVideoCodecH265Note.
  ///
  /// In en, this message translates to:
  /// **'H.265 encoding availability depends on your device.'**
  String get settingsVideoCodecH265Note;

  /// No description provided for @settingsVideoAudioDefault.
  ///
  /// In en, this message translates to:
  /// **'Default audio handling'**
  String get settingsVideoAudioDefault;

  /// No description provided for @settingsVideoFrameRateDefault.
  ///
  /// In en, this message translates to:
  /// **'Default frame rate'**
  String get settingsVideoFrameRateDefault;

  /// No description provided for @settingsBatchContinueOnError.
  ///
  /// In en, this message translates to:
  /// **'Continue on error'**
  String get settingsBatchContinueOnError;

  /// No description provided for @settingsBatchContinueOnErrorHint.
  ///
  /// In en, this message translates to:
  /// **'Skip a failing image and keep processing the rest of the batch.'**
  String get settingsBatchContinueOnErrorHint;

  /// No description provided for @settingsBatchApplyDefaults.
  ///
  /// In en, this message translates to:
  /// **'Apply default image settings'**
  String get settingsBatchApplyDefaults;

  /// No description provided for @settingsBatchApplyDefaultsHint.
  ///
  /// In en, this message translates to:
  /// **'New batches start with the default quality, format, and size cap saved here.'**
  String get settingsBatchApplyDefaultsHint;

  /// No description provided for @settingsBatchCleanupTemp.
  ///
  /// In en, this message translates to:
  /// **'Clean up temporary files after saving'**
  String get settingsBatchCleanupTemp;

  /// No description provided for @settingsBatchCleanupTempHint.
  ///
  /// In en, this message translates to:
  /// **'Remove intermediate files once a batch finishes saving.'**
  String get settingsBatchCleanupTempHint;

  /// No description provided for @settingsFilenameSuffixLabel.
  ///
  /// In en, this message translates to:
  /// **'Output filename suffix'**
  String get settingsFilenameSuffixLabel;

  /// No description provided for @settingsFilenameSuffixHint.
  ///
  /// In en, this message translates to:
  /// **'Inserted before the extension, e.g. photo_compressed.jpg'**
  String get settingsFilenameSuffixHint;

  /// No description provided for @settingsFilenameSuffixInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use 1–24 characters without: / \\ : * ? \" < > |'**
  String get settingsFilenameSuffixInvalid;

  /// No description provided for @settingsCacheSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Temporary cache size'**
  String get settingsCacheSizeLabel;

  /// No description provided for @settingsClearCacheAction.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get settingsClearCacheAction;

  /// No description provided for @settingsCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Temporary cache cleared.'**
  String get settingsCacheCleared;

  /// No description provided for @settingsCacheAlreadyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Temporary cache is already empty.'**
  String get settingsCacheAlreadyEmpty;

  /// No description provided for @settingsClearHistoryAction.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get settingsClearHistoryAction;

  /// No description provided for @settingsClearHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear compression history?'**
  String get settingsClearHistoryTitle;

  /// No description provided for @settingsClearHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Only the history list will be removed. Saved photos and videos in your gallery stay untouched.'**
  String get settingsClearHistoryBody;

  /// No description provided for @settingsHistoryCleared.
  ///
  /// In en, this message translates to:
  /// **'History cleared.'**
  String get settingsHistoryCleared;

  /// No description provided for @settingsHistoryAlreadyEmpty.
  ///
  /// In en, this message translates to:
  /// **'History is already empty.'**
  String get settingsHistoryAlreadyEmpty;

  /// No description provided for @settingsResetAllAction.
  ///
  /// In en, this message translates to:
  /// **'Reset all settings'**
  String get settingsResetAllAction;

  /// No description provided for @settingsResetAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset all settings?'**
  String get settingsResetAllTitle;

  /// No description provided for @settingsResetAllBody.
  ///
  /// In en, this message translates to:
  /// **'Language, theme, compression defaults, and filename suffix revert to defaults. History and saved media stay untouched.'**
  String get settingsResetAllBody;

  /// No description provided for @settingsResetAllDone.
  ///
  /// In en, this message translates to:
  /// **'Settings reset to defaults.'**
  String get settingsResetAllDone;

  /// No description provided for @settingsStorageError.
  ///
  /// In en, this message translates to:
  /// **'Could not complete that action right now.'**
  String get settingsStorageError;

  /// No description provided for @settingsConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get settingsConfirmAction;

  /// No description provided for @settingsCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get settingsCancelAction;

  /// No description provided for @settingsSaveSuffixAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get settingsSaveSuffixAction;

  /// No description provided for @settingsVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get settingsVersionLabel;

  /// No description provided for @settingsVersionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get settingsVersionUnavailable;

  /// No description provided for @settingsOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'100% on-device processing'**
  String get settingsOfflineTitle;

  /// No description provided for @settingsOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'All image and video compression runs locally on your device. No accounts, no servers, no uploads.'**
  String get settingsOfflineBody;

  /// No description provided for @settingsPrivacyPolicyLabel.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicyLabel;

  /// No description provided for @settingsLicensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get settingsLicensesLabel;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicyTitle;

  /// No description provided for @privacyPolicySectionLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Processed on your device only'**
  String get privacyPolicySectionLocalTitle;

  /// No description provided for @privacyPolicySectionLocalBody.
  ///
  /// In en, this message translates to:
  /// **'Quvlox Compressor works completely offline. Your photos, videos, and usage data are never sent to any external server.'**
  String get privacyPolicySectionLocalBody;

  /// No description provided for @privacyPolicySectionMetadataTitle.
  ///
  /// In en, this message translates to:
  /// **'Metadata protection'**
  String get privacyPolicySectionMetadataTitle;

  /// No description provided for @privacyPolicySectionMetadataBody.
  ///
  /// In en, this message translates to:
  /// **'Keeping photo metadata (such as GPS location and camera details) is off by default to protect your privacy.'**
  String get privacyPolicySectionMetadataBody;

  /// No description provided for @privacyPolicySectionStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Local storage & full control'**
  String get privacyPolicySectionStorageTitle;

  /// No description provided for @privacyPolicySectionStorageBody.
  ///
  /// In en, this message translates to:
  /// **'Preferences and compression history stay strictly on your device. You can clear cache, clear history, or reset settings anytime from Settings.'**
  String get privacyPolicySectionStorageBody;

  /// No description provided for @privacyPolicySectionPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get privacyPolicySectionPermissionsTitle;

  /// No description provided for @privacyPolicySectionPermissionsBody.
  ///
  /// In en, this message translates to:
  /// **'The app requests permission only to save photos and videos to your gallery, and never reads your full library.'**
  String get privacyPolicySectionPermissionsBody;

  /// No description provided for @privacyPolicyHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Private by design — 100% offline'**
  String get privacyPolicyHeroTitle;

  /// No description provided for @privacyPolicyHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Every compression runs locally on your device. No accounts, no servers, no uploads.'**
  String get privacyPolicyHeroBody;

  /// No description provided for @privacyPolicyFooter.
  ///
  /// In en, this message translates to:
  /// **'Local-only policy · Zero analytics or tracking'**
  String get privacyPolicyFooter;

  /// No description provided for @settingsDimensionCap.
  ///
  /// In en, this message translates to:
  /// **'{size} px'**
  String settingsDimensionCap(int size);

  /// No description provided for @batchItemCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get batchItemCancelled;

  /// No description provided for @batchCancelling.
  ///
  /// In en, this message translates to:
  /// **'Stopping after current image…'**
  String get batchCancelling;

  /// No description provided for @batchCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Batch cancelled'**
  String get batchCancelledTitle;

  /// No description provided for @batchCountsWithCancelled.
  ///
  /// In en, this message translates to:
  /// **'{ok} done · {failed} failed · {cancelled} cancelled'**
  String batchCountsWithCancelled(String ok, String failed, String cancelled);

  /// No description provided for @batchSaveAllAction.
  ///
  /// In en, this message translates to:
  /// **'Save all'**
  String get batchSaveAllAction;

  /// No description provided for @batchSaveAllCount.
  ///
  /// In en, this message translates to:
  /// **'Save all ({count})'**
  String batchSaveAllCount(String count);

  /// No description provided for @batchSavingAllProgress.
  ///
  /// In en, this message translates to:
  /// **'Saving {current} of {total}…'**
  String batchSavingAllProgress(String current, String total);

  /// No description provided for @batchSaveAllDone.
  ///
  /// In en, this message translates to:
  /// **'Saved {saved} · {failed} failed'**
  String batchSaveAllDone(String saved, String failed);

  /// No description provided for @batchAllAlreadySaved.
  ///
  /// In en, this message translates to:
  /// **'All completed images are already saved.'**
  String get batchAllAlreadySaved;

  /// No description provided for @batchItemSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get batchItemSaved;

  /// No description provided for @batchCompareHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a completed image to compare before & after'**
  String get batchCompareHint;

  /// No description provided for @batchCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'Before & after'**
  String get batchCompareTitle;

  /// No description provided for @batchCompareAction.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get batchCompareAction;

  /// No description provided for @batchNoCompletedToSave.
  ///
  /// In en, this message translates to:
  /// **'No completed images to save.'**
  String get batchNoCompletedToSave;

  String get resizeTitle;
  String get resizeHomeCta;
  String get resizeHomeHint;
  String get resizePlatformInstagram;
  String get resizePlatformFacebook;
  String get resizePlatformX;
  String get resizePlatformYouTube;
  String get resizePlatformLinkedIn;
  String get resizePlatformCustom;
  String get resizePresetSquare;
  String get resizePresetPortrait;
  String get resizePresetStoryReels;
  String get resizePresetPost;
  String get resizePresetCover;
  String get resizePresetStory;
  String get resizePresetHeader;
  String get resizePresetThumbnail;
  String get resizePresetChannelBanner;
  String get resizePresetBanner;
  String get resizePresetProfile;
  String get resizeFitCrop;
  String get resizeFitPad;
  String get resizeFitStretch;
  String get resizeBackgroundWhite;
  String get resizeBackgroundBlack;
  String get resizeBackgroundTransparent;
  String get resizeWidth;
  String get resizeHeight;
  String get resizeLockAspect;
  String get resizeKeepMetadata;
  String get resizeOutputFormat;
  String get resizeFormatJpeg;
  String get resizeFormatPng;
  String get resizeFormatWebp;
  String get resizeFormatSameAsOriginal;
  String get resizeQuality;
  String get resizeAllowUpscale;
  String get resizeUpscaleWarning;
  String get resizeClampAction;
  String get resizeAllowUpscaleAction;
  String get resizeRunAction;
  String get resizeProgress;
  String get resizePreview;
  String get resizeFailureEmpty;
  String get resizeFailureTooLarge;
  String get resizeFailureUndecodable;
  String get resizeFailureInvalidDimensions;
  String get resizeFailureUnsupportedFormat;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
