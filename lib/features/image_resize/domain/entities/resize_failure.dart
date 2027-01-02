/// Why a resize could not be completed.
enum ResizeFailureCode {
  emptySource,
  tooLarge,
  undecodable,
  invalidDimensions,
  unsupportedFormat,
}

/// A resize failure that carries a stable code for localized presentation.
class ResizeFailure implements Exception {
  const ResizeFailure(this.code, {this.detail});

  final ResizeFailureCode code;
  final String? detail;

  @override
  String toString() =>
      'ResizeFailure(${code.name}${detail == null ? '' : ': $detail'})';
}
