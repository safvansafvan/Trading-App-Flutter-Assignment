import 'package:equatable/equatable.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';

/// A filled market order. Orders are immutable records of what happened.
class Order extends Equatable {
  const Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
    required this.timestamp,
    this.realizedPnl,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;

  /// Execution price: the LTP at the moment the order was submitted.
  final Money price;
  final DateTime timestamp;

  /// Profit or loss locked in by a sell (proceeds − cost of the shares sold).
  /// `null` for buys.
  final Money? realizedPnl;

  /// `quantity × price`, exact.
  Money get value => price.times(quantity);

  @override
  List<Object?> get props => [
    id,
    symbol,
    side,
    quantity,
    price,
    timestamp,
    realizedPnl,
  ];
}
