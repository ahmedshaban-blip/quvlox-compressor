import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/compression_failure.dart';

/// Turns a compression failure into the user's own language.
String compressFailureMessage(
  AppLocalizations l10n,
  CompressionFailureCode code,
) {
  return switch (code) {
    CompressionFailureCode.undecodable => l10n.failureUndecodable,
    CompressionFailureCode.emptySource => l10n.failureEmpty,
    CompressionFailureCode.tooLarge => l10n.failureTooLarge,
    CompressionFailureCode.unsupportedFormat => l10n.failureUnsupportedFormat,
  };
}
