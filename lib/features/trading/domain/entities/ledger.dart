import 'package:equatable/equatable.dart';
import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/holding.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order_validation.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/usecases/validate_order.dart';

/// Result of executing an order: the next ledger and the order record.
class OrderFill {
  const OrderFill({required this.ledger, required this.order});

  final Ledger ledger;
  final Order order;
}

/// The whole simulated account: wallet balance, holdings and order history.
///
/// It is one immutable aggregate on purpose. An order changes the balance, the
/// holding and the history together, so [execute] returns a *new* ledger that
/// either contains all of those changes or does not exist at all. That is what
/// makes persisting an order atomic.
class Ledger extends Equatable {
  const Ledger({
    required this.balance,
    this.holdings = const [],
    this.orders = const [],
    this.orderSeq = 0,
  });

  factory Ledger.initial() => const Ledger(balance: AppConfig.startingBalance);

  final Money balance;
  final List<Holding> holdings;

  /// Newest first.
  final List<Order> orders;

  /// Last order number handed out. Never decreases, so ids stay unique even
  /// when old orders are trimmed from [orders].
  final int orderSeq;

  Holding? holdingOf(String symbol) {
    for (final holding in holdings) {
      if (holding.symbol == symbol) return holding;
    }
    return null;
  }

  int heldQuantity(String symbol) => holdingOf(symbol)?.quantity ?? 0;

  /// Executes a market order at [price].
  ///
  /// * **Buy**: balance −= `price × qty`; the holding is created or grows and
  ///   its cost basis increases by exactly what was paid.
  /// * **Sell**: balance += `price × qty`; the cost basis shrinks in proportion
  ///   to the shares sold (average cost is unchanged); a holding that reaches
  ///   zero is removed. The realised P&L is recorded on the order.
  ///
  /// Throws [OrderRejectedException] if the order is not valid *right now*.
  OrderFill execute({
    required String symbol,
    required OrderSide side,
    required int quantity,
    required Money price,
    required DateTime at,
  }) {
    final validation = ValidateOrder.validateQuantity(
      quantity: quantity,
      side: side,
      symbol: symbol,
      price: price,
      balance: balance,
      heldQuantity: heldQuantity(symbol),
    );
    if (!validation.isValid) {
      throw OrderRejectedException(validation.message ?? 'Order rejected.');
    }

    final value = price.times(quantity);
    final existing = holdingOf(symbol);

    late final Money nextBalance;
    late final List<Holding> nextHoldings;
    Money? realizedPnl;

    switch (side) {
      case OrderSide.buy:
        nextBalance = balance - value;
        final updated = existing == null
            ? Holding(symbol: symbol, quantity: quantity, invested: value)
            : existing.copyWith(
                quantity: existing.quantity + quantity,
                invested: existing.invested + value,
              );
        nextHoldings = existing == null
            ? [...holdings, updated]
            : [for (final h in holdings) h.symbol == symbol ? updated : h];

      case OrderSide.sell:
        // validateQuantity guarantees `existing` is non-null and big enough.
        final held = existing!;
        nextBalance = balance + value;
        final remainingQty = held.quantity - quantity;
        final costOfSold = remainingQty == 0
            ? held.invested
            : held.invested.times(quantity).dividedBy(held.quantity);
        realizedPnl = value - costOfSold;
        nextHoldings = remainingQty == 0
            ? holdings.where((h) => h.symbol != symbol).toList()
            : [
                for (final h in holdings)
                  h.symbol == symbol
                      ? h.copyWith(
                          quantity: remainingQty,
                          invested: held.invested - costOfSold,
                        )
                      : h,
              ];
    }

    final seq = orderSeq + 1;
    final order = Order(
      id: 'ORD-${seq.toString().padLeft(6, '0')}',
      symbol: symbol,
      side: side,
      quantity: quantity,
      price: price,
      timestamp: at,
      realizedPnl: realizedPnl,
    );

    final history = [order, ...orders];
    return OrderFill(
      order: order,
      ledger: Ledger(
        balance: nextBalance,
        holdings: nextHoldings,
        orders: history.length > AppConfig.maxStoredOrders
            ? history.sublist(0, AppConfig.maxStoredOrders)
            : history,
        orderSeq: seq,
      ),
    );
  }

  @override
  List<Object?> get props => [balance, holdings, orders, orderSeq];
}
