/// The two languages the app speaks.
///
/// Pure Dart: the ISO code is the ARB locale and the value written to disk, so
/// the Cubit that holds it can be tested without a widget tree.
enum AppLanguage {
  arabic('ar'),
  english('en');

  const AppLanguage(this.code);

  /// The ISO 639-1 code, which is also the ARB locale.
  final String code;

  /// Reads a stored code, falling back to Arabic when nothing was stored.
  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (AppLanguage language) => language.code == code,
      orElse: () => AppLanguage.arabic,
    );
  }
}
