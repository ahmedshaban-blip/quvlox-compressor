/// The two themes the app ships.
///
/// Pure Dart on purpose: the Cubit that holds this state is unit-tested
/// without a widget tree, and the mapping to Flutter's own `ThemeMode`
/// happens in the app layer, not here.
enum AppThemeMode { light, dark }
