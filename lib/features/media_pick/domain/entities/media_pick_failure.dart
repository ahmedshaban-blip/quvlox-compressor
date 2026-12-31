/// Why a file could not be read after the user chose it.
enum MediaPickFailureCode { unreadable, tooLarge }

/// A pick that failed for a reason worth telling the user about.
class MediaPickFailure implements Exception {
  const MediaPickFailure(this.code, {this.detail});

  final MediaPickFailureCode code;
  final String? detail;

  @override
  String toString() =>
      'MediaPickFailure(${code.name}${detail == null ? '' : ': $detail'})';
}
