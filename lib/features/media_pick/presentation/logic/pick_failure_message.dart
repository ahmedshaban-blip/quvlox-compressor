import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/media_pick_failure.dart';

/// Turns a pick failure into the user's own language.
String pickFailureMessage(AppLocalizations l10n, MediaPickFailureCode code) {
  return switch (code) {
    MediaPickFailureCode.unreadable => l10n.failurePickUnreadable,
    MediaPickFailureCode.tooLarge => l10n.failureTooLarge,
  };
}
