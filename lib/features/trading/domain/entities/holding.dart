import 'package:equatable/equatable.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';

/// A position in one stock.
///
/// The cost basis is kept as the **total amount invested** (exact paise) and
/// the average cost is derived from it. Storing a rounded average instead
/// would let `quantity × average` drift from what was really paid; storing the
/// total keeps every aggregate (invested, P&L) exact.
class Holding extends Equatable {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.invested,
  });

  final String symbol;
  final int quantity;

  /// Total cost of the shares currently held.
  final Money invested;

  /// Average cost per share, rounded to the nearest paisa for display.
  Money get averageCost =>
      quantity == 0 ? Money.zero : invested.dividedBy(quantity);

  Holding copyWith({int? quantity, Money? invested}) => Holding(
    symbol: symbol,
    quantity: quantity ?? this.quantity,
    invested: invested ?? this.invested,
  );

  @override
  List<Object?> get props => [symbol, quantity, invested];
}
