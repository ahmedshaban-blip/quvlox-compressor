/// Why a file could not be compressed.
///
/// A code, not a sentence: the screen turns it into a localised message, so
/// nothing here is ever shown to anyone in one language only.
enum CompressionFailureCode {
  undecodable,
  emptySource,
  tooLarge,

  /// The chosen output format needs an engine this platform does not have.
  unsupportedFormat,
}

/// A compression that could not happen, with the reason.
class CompressionFailure implements Exception {
  const CompressionFailure(this.code, {this.detail});

  final CompressionFailureCode code;

  /// For the log, never for the screen.
  final String? detail;

  @override
  String toString() =>
      'CompressionFailure(${code.name}${detail == null ? '' : ': $detail'})';
}
