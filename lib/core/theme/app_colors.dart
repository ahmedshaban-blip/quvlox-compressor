import 'package:material_ui/material_ui.dart';

/// The Quvlox Studio palette as semantic tokens.
///
/// The values are the identity's own, taken from `tokens.css` in the Quvlox
/// Splitter site; nothing here was picked by hand. Light and dark are the only
/// two themes the app ships.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceSubtle,
    required this.surfaceElevated,
    required this.scrim,
    required this.primary,
    required this.primaryHover,
    required this.onPrimary,
    required this.accent,
    required this.accentHover,
    required this.onAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderSubtle,
    required this.success,
    required this.warning,
    required this.error,
    required this.disabledBackground,
    required this.disabledText,
    required this.focusRing,
  });

  final Color background;
  final Color surface;
  final Color surfaceSubtle;
  final Color surfaceElevated;
  final Color scrim;
  final Color primary;
  final Color primaryHover;
  final Color onPrimary;
  final Color accent;
  final Color accentHover;
  final Color onAccent;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderSubtle;
  final Color success;
  final Color warning;
  final Color error;
  final Color disabledBackground;
  final Color disabledText;
  final Color focusRing;

  /// Exact image-canvas colors used by the resize preview and encoder choices.
  Color get imagePadWhite => const Color(0xFFFFFFFF);
  Color get imagePadBlack => const Color(0xFF000000);

  static const AppColors light = AppColors(
    background: Color(0xFFF8FAFC),
    surface: Color(0xFFE6F4F1),
    surfaceSubtle: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFFFFF),
    scrim: Color(0x66081217),
    primary: Color(0xFF0F4C5C),
    primaryHover: Color(0xFF0B3945),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFE85D3F),
    accentHover: Color(0xFFD1492B),
    onAccent: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    borderSubtle: Color(0xFFD1E5E0),
    success: Color(0xFF15803D),
    warning: Color(0xFFB45309),
    error: Color(0xFFB91C1C),
    disabledBackground: Color(0xFFE2E8F0),
    disabledText: Color(0xFF94A3B8),
    focusRing: Color(0xFF16A37F),
  );

  static const AppColors dark = AppColors(
    background: Color(0xFF081217),
    surface: Color(0xFF0F1E26),
    surfaceSubtle: Color(0xFF142630),
    surfaceElevated: Color(0xFF1A313D),
    scrim: Color(0xB3020608),
    primary: Color(0xFF16A37F),
    primaryHover: Color(0xFF1ED1A3),
    onPrimary: Color(0xFF081217),
    accent: Color(0xFFF07156),
    accentHover: Color(0xFFFF856B),
    onAccent: Color(0xFF081217),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF94A3B8),
    borderSubtle: Color(0xFF1E3540),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
    error: Color(0xFFEF4444),
    disabledBackground: Color(0xFF16252D),
    disabledText: Color(0xFF475569),
    focusRing: Color(0xFF22D3EE),
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceSubtle,
    Color? surfaceElevated,
    Color? scrim,
    Color? primary,
    Color? primaryHover,
    Color? onPrimary,
    Color? accent,
    Color? accentHover,
    Color? onAccent,
    Color? textPrimary,
    Color? textSecondary,
    Color? borderSubtle,
    Color? success,
    Color? warning,
    Color? error,
    Color? disabledBackground,
    Color? disabledText,
    Color? focusRing,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      scrim: scrim ?? this.scrim,
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      accentHover: accentHover ?? this.accentHover,
      onAccent: onAccent ?? this.onAccent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      disabledBackground: disabledBackground ?? this.disabledBackground,
      disabledText: disabledText ?? this.disabledText,
      focusRing: focusRing ?? this.focusRing,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentHover: Color.lerp(accentHover, other.accentHover, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      disabledBackground: Color.lerp(
        disabledBackground,
        other.disabledBackground,
        t,
      )!,
      disabledText: Color.lerp(disabledText, other.disabledText, t)!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
    );
  }
}
