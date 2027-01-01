import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/services/video_compressor.dart';

/// Turns a video failure into the user's own language.
String videoFailureMessage(AppLocalizations l10n, VideoFailureCode code) {
  return switch (code) {
    VideoFailureCode.unreadable => l10n.videoFailureUnreadable,
    VideoFailureCode.unsupported => l10n.videoFailureUnsupported,
    VideoFailureCode.engineMissing => l10n.videoFailureEngineMissing,
    VideoFailureCode.notEnoughSpace => l10n.videoFailureNotEnoughSpace,
    VideoFailureCode.failed => l10n.videoFailureGeneric,
  };
}
