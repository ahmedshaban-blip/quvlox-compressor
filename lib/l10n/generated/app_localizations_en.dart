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
  String get homeHeadline => 'Compress a video or an image';

  @override
  String get homeBody =>
      'Everything happens on this device. Nothing is uploaded, and the app works offline.';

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
  String get pickImageCta => 'Choose a file from this device';

  @override
  String get pickingFile => 'Opening…';

  @override
  String get compressTitle => 'Compress image';

  @override
  String get qualityLabel => 'Quality';

  @override
  String get maxSizeLabel => 'Largest side';

  @override
  String get sizeOriginal => 'Original';

  @override
  String get formatLabel => 'Format';

  @override
  String get compressAction => 'Compress it';

  @override
  String get compressing => 'Compressing on this device…';

  @override
  String resultSaved(int percent) {
    return 'Saved $percent%';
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
  String get savedLabel => 'Saved.';

  @override
  String get savingFile => 'Saving…';

  @override
  String get saveFailedLabel => 'We could not save the file.';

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
}
