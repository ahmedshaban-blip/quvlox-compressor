import 'package:material_ui/material_ui.dart';

/// The three type roles of the identity.
///
/// Plus Jakarta Sans is the interface face, Space Grotesk the display face and
/// JetBrains Mono the numerals, so a size or a number never reads as body copy.
/// The families are bundled in `assets/fonts`; no font is downloaded at runtime.
abstract final class AppTypography {
  static const String uiFamily = 'PlusJakartaSans';
  static const String displayFamily = 'SpaceGrotesk';
  static const String monoFamily = 'JetBrainsMono';

  /// The Arabic face. The Latin faces carry no Arabic glyphs, so without this
  /// fallback Arabic renders in whatever the platform picks, which is not the
  /// identity. IBM Plex Sans Arabic is the family the identity already uses.
  static const String arabicFamily = 'IBMPlexSansArabic';
  static const List<String> fallback = <String>[arabicFamily];

  static const TextStyle display = TextStyle(
    fontFamily: displayFamily,
    fontSize: 32,
    height: 1.2,
    fontFamilyFallback: fallback,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
  );

  static const TextStyle title = TextStyle(
    fontFamily: uiFamily,
    fontSize: 20,
    height: 1.3,
    fontFamilyFallback: fallback,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle body = TextStyle(
    fontFamily: uiFamily,
    fontSize: 16,
    height: 1.55,
    fontFamilyFallback: fallback,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle label = TextStyle(
    fontFamily: uiFamily,
    fontSize: 13,
    height: 1.4,
    fontFamilyFallback: fallback,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle numeric = TextStyle(
    fontFamily: monoFamily,
    fontSize: 16,
    height: 1.4,
    fontFamilyFallback: fallback,
    fontWeight: FontWeight.w500,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle numericSmall = TextStyle(
    fontFamily: monoFamily,
    fontSize: 12,
    height: 1.3,
    fontFamilyFallback: fallback,
    fontWeight: FontWeight.w500,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
