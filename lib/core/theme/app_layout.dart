/// Layout numbers that are not spacing steps.
///
/// Kept apart from [AppSpacing] because these describe how wide a column of
/// text may get, not how far apart two things sit.
abstract final class AppLayout {
  /// The widest the reading column gets on a desktop or web window.
  ///
  /// Past this width a line of text is hard to follow, so the column stops
  /// growing and stays against the start edge of the screen.
  static const double contentMax = 640;
}
