import 'package:equatable/equatable.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';

/// A holding valued at the current market price.
///
/// Everything here is derived from exact integers: `currentValue` is
/// `ltp × quantity` and `pnl` is `currentValue − invested`, so a row's numbers
/// always add up to the portfolio totals without rounding differences.
class HoldingPosition extends Equatable {
  const HoldingPosition({
    required this.symbol,
    required this.quantity,
    required this.invested,
    required this.averageCost,
    required this.ltp,
  });

  final String symbol;
  final int quantity;

  /// Total cost of the shares held.
  final Money invested;

  /// Average cost per share (display only; [invested] is the exact figure).
  final Money averageCost;

  /// Live last traded price.
  final Money ltp;

  Money get currentValue => ltp.times(quantity);

  /// Unrealised profit or loss.
  Money get pnl => currentValue - invested;

  /// P&L as a percentage of the amount invested, in basis points.
  int get pnlBps => pnl.basisPointsOf(invested);

  @override
  List<Object?> get props => [symbol, quantity, invested, averageCost, ltp];
}
