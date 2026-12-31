/// The spacing scale, in logical pixels.
///
/// Four-point steps, which is what the Quvlox identity uses; a layout that
/// needs a value between two steps takes the larger one rather than inventing
/// a number.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}
