/// What a JPEG of a given size and quality will weigh, near enough to show
/// before running.
///
/// The numbers are measured, not guessed: a noisy 1200 × 900 test image (noise
/// is what makes a photo big) was encoded with the same pure-Dart engine at
/// each quality and the bytes per pixel recorded. Between the measured points
/// the value is interpolated. A real photograph can differ by a third either
/// way, which is why the screen says "about" and the real size is shown after.
const Map<int, double> _bitsPerPixel = <int, double>{
  10: 0.228,
  20: 0.245,
  30: 0.350,
  40: 0.515,
  50: 0.695,
  60: 0.925,
  70: 1.442,
  80: 2.614,
  90: 5.888,
  100: 17.047,
};

/// The estimate for one JPEG, in bytes.
///
/// [sourceBytes] is the file in hand. A picture that already weighs less than
/// the model predicts is less detailed than the picture the table was measured
/// on, so the file itself is the ceiling the estimate will show: telling
/// someone their 48 KB photo will become 457 KB is worse than useless, and the
/// result screen is where a real increase is reported.
int estimateJpegBytes({
  required int width,
  required int height,
  required int quality,
  int? sourceBytes,
}) {
  final int pixels = width * height;
  if (pixels <= 0) return 0;
  final int modelled = (pixels * _bitsPerPixelAt(quality) / 8).round();
  if (sourceBytes != null && sourceBytes > 0 && modelled > sourceBytes) {
    return sourceBytes;
  }
  return modelled;
}

double _bitsPerPixelAt(int quality) {
  final int q = quality.clamp(1, 100);
  final List<int> points = _bitsPerPixel.keys.toList()..sort();
  if (q <= points.first) return _bitsPerPixel[points.first]!;
  if (q >= points.last) return _bitsPerPixel[points.last]!;
  for (int i = 0; i < points.length - 1; i++) {
    final int low = points[i];
    final int high = points[i + 1];
    if (q >= low && q <= high) {
      final double t = (q - low) / (high - low);
      return _bitsPerPixel[low]! +
          (_bitsPerPixel[high]! - _bitsPerPixel[low]!) * t;
    }
  }
  return _bitsPerPixel[points.last]!;
}
