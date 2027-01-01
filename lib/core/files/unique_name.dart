/// A file name that does not already exist in the folder.
///
/// Compressing the same video twice must not quietly overwrite the first
/// result: the second one becomes `-compressed-2`, then `-compressed-3`.
String uniqueName({
  required String base,
  required String extension,
  required bool Function(String name) exists,
}) {
  final String first = '$base.$extension';
  if (!exists(first)) return first;
  for (int index = 2; index < 1000; index++) {
    final String candidate = '$base-$index.$extension';
    if (!exists(candidate)) return candidate;
  }
  return '$base-${DateTime.now().millisecondsSinceEpoch}.$extension';
}
