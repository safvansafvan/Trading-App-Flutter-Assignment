import 'package:flutter/foundation.dart';
import 'package:trading_app_flutter_assignment/core/constants/app_data.dart';
import 'package:trading_app_flutter_assignment/core/extension/number_formate.dart';

/// An amount of Indian rupees stored as an **integer number of paise**.
///
/// All money in the app (prices, balances, order values, P&L) is a [Money].
/// Integer arithmetic is exact, so `quantity × price` never drifts the way
/// `double` math does (`0.1 + 0.2 != 0.3`). Doubles are never used to
/// calculate anything; they only appear in the UI layer for pixel values.
@immutable
final class Money implements Comparable<Money> {
  const Money(this.paise);

  static const Money zero = Money(0);

  final int paise;

  /// Parses a plain decimal such as `"1234"`, `"1234.5"` or `"1234.56"`.
  ///
  /// Returns `null` for anything else (signs, exponents, more than two
  /// decimals…) rather than silently rounding user input.
  static Money? tryParse(String input) {
    final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(input.trim());
    if (match == null) return null;
    final rupees = int.tryParse(match.group(1)!);
    if (rupees == null) return null;
    final fraction = (match.group(2) ?? '').padRight(2, '0');
    return Money(rupees * 100 + int.parse(fraction));
  }

  Money operator +(Money other) => Money(paise + other.paise);
  Money operator -(Money other) => Money(paise - other.paise);
  Money operator -() => Money(-paise);

  bool operator <(Money other) => paise < other.paise;
  bool operator <=(Money other) => paise <= other.paise;
  bool operator >(Money other) => paise > other.paise;
  bool operator >=(Money other) => paise >= other.paise;

  /// `price × quantity`, exact.
  Money times(int quantity) => Money(paise * quantity);

  /// `this / divisor`, rounded half away from zero to the nearest paisa.
  Money dividedBy(int divisor) => Money(roundedDiv(paise, divisor));

  Money abs() => Money(paise.abs());

  bool get isZero => paise == 0;
  bool get isNegative => paise < 0;
  bool get isPositive => paise > 0;

  /// `this / base` expressed in basis points (1 bp = 0.01 %), rounded half
  /// away from zero. Returns 0 when [base] is zero.
  int basisPointsOf(Money base) {
    if (base.isZero) return 0;
    return roundedDiv(paise * 10000, base.paise);
  }

  /// `₹12,34,567.89`. With [signed] a `+` is added to positive amounts.
  String format({bool symbol = true, bool signed = false}) {
    final abs = paise.abs();
    final rupees = NumberFormate.indianGrouping(abs ~/ 100);
    final fraction = (abs % 100).toString().padLeft(2, '0');
    final sign = paise < 0 ? '-' : (signed && paise > 0 ? '+' : '');
    return '$sign${symbol ? rupeeSymbol : ''}$rupees.$fraction';
  }

  @override
  int compareTo(Money other) => paise.compareTo(other.paise);

  @override
  bool operator ==(Object other) => other is Money && other.paise == paise;

  @override
  int get hashCode => paise.hashCode;

  @override
  String toString() => format();
}

/// Integer division rounded half away from zero (no floating point).
int roundedDiv(int numerator, int denominator) {
  assert(denominator != 0, 'division by zero');
  final negative = (numerator < 0) != (denominator < 0);
  final n = numerator.abs();
  final d = denominator.abs();
  final quotient = (n * 2 + d) ~/ (d * 2);
  return negative ? -quotient : quotient;
}
