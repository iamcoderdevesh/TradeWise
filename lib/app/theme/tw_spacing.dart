/// TradeWise spacing tokens.
///
/// 4pt base scale. Use these instead of hardcoded padding/margin values
/// where a recurring design-system value is needed.
abstract final class TWSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double xxxxl = 40;

  /// Standard tab/page animation duration.
  static const Duration kTabScrollDuration = Duration(milliseconds: 300);
}
