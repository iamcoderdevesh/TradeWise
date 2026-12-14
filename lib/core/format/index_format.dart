/// Index-specific display formatting.
///
/// Shared by the [IndexStrip] component. Keeps index formatting separate from
/// Watchlist-specific instrument formatting (which remains in
/// `features/watchlist/presentation/watchlist_number_format.dart`).
library;

/// Formats a price with thousands grouping and two decimals.
/// e.g., `1243.1` → `1,243.10`
String formatIndexPrice(double value) {
  final String fixed = value.toStringAsFixed(2);
  final int dot = fixed.indexOf('.');
  final String whole = fixed.substring(0, dot);
  final String fraction = fixed.substring(dot);
  final bool isNegative = whole.startsWith('-');
  final String digits = isNegative ? whole.substring(1) : whole;

  final StringBuffer grouped = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      grouped.write(',');
    }
    grouped.write(digits[i]);
  }

  return '${isNegative ? '-' : ''}$grouped$fraction';
}

/// Formats a signed change value with explicit '+' for gains.
/// e.g., `13.1` → `+1,243.10`, `-104.62` → `-1,243.10`
String formatIndexSigned(double value) {
  if (value == 0) {
    return formatIndexPrice(0);
  }
  return value > 0 ? '+${formatIndexPrice(value)}' : formatIndexPrice(value);
}

/// Formats a signed percentage with % suffix.
/// e.g., `1.06` → `+1.06%`, `-0.42` → `-0.42%`
String formatIndexPercent(double value) => '${formatIndexSigned(value)}%';
