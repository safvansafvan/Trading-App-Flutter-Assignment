import 'package:equatable/equatable.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';

enum PriceTrend { up, down, flat }

/// Immutable snapshot of a stock's price at a moment in time.
class Quote extends Equatable {
  const Quote({
    required this.symbol,
    required this.ltp,
    required this.previousClose,
  });

  final String symbol;

  /// Last traded price.
  final Money ltp;
  final Money previousClose;

  /// Absolute change versus the previous close.
  Money get change => ltp - previousClose;

  /// Change versus the previous close in basis points (100 bps = 1 %).
  int get changeBps => change.basisPointsOf(previousClose);

  PriceTrend get trend => change.isPositive
      ? PriceTrend.up
      : change.isNegative
      ? PriceTrend.down
      : PriceTrend.flat;

  @override
  List<Object?> get props => [symbol, ltp, previousClose];
}
