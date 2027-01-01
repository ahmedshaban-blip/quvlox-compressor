import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/core/theme/app_colors.dart';

/// WCAG 2.1 relative luminance of a colour.
double _luminance(int argb) {
  double channel(int value) {
    final double c = value / 255;
    return c <= 0.03928
        ? c / 12.92
        : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel((argb >> 16) & 0xFF) +
      0.7152 * channel((argb >> 8) & 0xFF) +
      0.0722 * channel(argb & 0xFF);
}

double _ratio(int a, int b) {
  final double la = _luminance(a);
  final double lb = _luminance(b);
  final double hi = math.max(la, lb);
  final double lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

/// Colour values arrive as `Color`, which only exposes its channels through
/// the deprecated accessors on some versions; `toARGB32` is the stable one.
int _argb(dynamic color) => color.toARGB32() as int;

void main() {
  for (final MapEntry<String, AppColors> theme in <String, AppColors>{
    'light': AppColors.light,
    'dark': AppColors.dark,
  }.entries) {
    group('${theme.key} theme keeps its body text readable', () {
      test('primary text on the page background', () {
        expect(
          _ratio(_argb(theme.value.textPrimary), _argb(theme.value.background)),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('secondary text on the page background', () {
        expect(
          _ratio(
            _argb(theme.value.textSecondary),
            _argb(theme.value.background),
          ),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('label on a filled primary button', () {
        expect(
          _ratio(_argb(theme.value.onPrimary), _argb(theme.value.primary)),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('an error message is readable', () {
        expect(
          _ratio(_argb(theme.value.error), _argb(theme.value.background)),
          greaterThanOrEqualTo(4.5),
        );
      });
    });
  }
}
