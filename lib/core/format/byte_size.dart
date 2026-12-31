/// A file size the way a person reads it: 1.4 MB, 812 KB, 96 B.
///
/// Decimal units, because that is what phones and file managers show.
String formatByteSize(int bytes) {
  if (bytes < 1000) return '$bytes B';
  const List<String> units = <String>['KB', 'MB', 'GB'];
  double value = bytes / 1000;
  int unit = 0;
  while (value >= 1000 && unit < units.length - 1) {
    value /= 1000;
    unit++;
  }
  final String digits = value >= 100
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
  return '$digits ${units[unit]}';
}
