import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/ledger.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order_validation.dart';

final _t0 = DateTime(2026, 12, 9, 10, 30);

Ledger _buy(Ledger ledger, String symbol, int qty, int pricePaise) => ledger
    .execute(
      symbol: symbol,
      side: OrderSide.buy,
      quantity: qty,
      price: Money(pricePaise),
      at: _t0,
    )
    .ledger;

Ledger _sell(Ledger ledger, String symbol, int qty, int pricePaise) => ledger
    .execute(
      symbol: symbol,
      side: OrderSide.sell,
      quantity: qty,
      price: Money(pricePaise),
      at: _t0,
    )
    .ledger;

void main() {
  group('buy', () {
    test('deducts qty x LTP from the wallet and creates a holding', () {
      final fill = Ledger.initial().execute(
        symbol: 'RELIANCE',
        side: OrderSide.buy,
        quantity: 10,
        price: const Money(134260), // ₹1,342.60
        at: _t0,
      );
      expect(fill.order.value, const Money(1342600)); // ₹13,426.00 exactly
      expect(
        fill.ledger.balance,
        AppConfig.startingBalance - const Money(1342600),
      );
      final holding = fill.ledger.holdingOf('RELIANCE')!;
      expect(holding.quantity, 10);
      expect(holding.invested, const Money(1342600));
      expect(holding.averageCost, const Money(134260));
    });

    test('a second buy updates quantity and the weighted average cost', () {
      var ledger = _buy(Ledger.initial(), 'TCS', 10, 300000); // ₹3,000
      ledger = _buy(ledger, 'TCS', 30, 320000); // ₹3,200
      final holding = ledger.holdingOf('TCS')!;
      expect(holding.quantity, 40);
      expect(holding.invested, const Money(300000 * 10 + 320000 * 30));
      // (10x3000 + 30x3200) / 40 = 3150
      expect(holding.averageCost, const Money(315000));
      expect(ledger.holdings, hasLength(1), reason: 'updated, not duplicated');
    });

    test('order is recorded newest first with a unique sequential id', () {
      var ledger = _buy(Ledger.initial(), 'TCS', 1, 100);
      ledger = _buy(ledger, 'INFY', 1, 100);
      expect(ledger.orders.map((o) => o.symbol), ['INFY', 'TCS']);
      expect(ledger.orders.map((o) => o.id), ['ORD-000002', 'ORD-000001']);
      expect(ledger.orderSeq, 2);
    });

    test('is rejected when it exceeds the balance, changing nothing', () {
      final ledger = _buy(Ledger.initial(), 'TCS', 1, 100);
      expect(
        () => ledger.execute(
          symbol: 'TCS',
          side: OrderSide.buy,
          quantity: 1,
          price: ledger.balance + const Money(1),
          at: _t0,
        ),
        throwsA(isA<OrderRejectedException>()),
      );
      // the original object is immutable and untouched
      expect(ledger.holdingOf('TCS')!.quantity, 1);
    });
  });

  group('sell', () {
    test('credits the wallet and reduces the holding quantity', () {
      var ledger = _buy(Ledger.initial(), 'INFY', 20, 150000);
      final before = ledger.balance;
      final fill = ledger.execute(
        symbol: 'INFY',
        side: OrderSide.sell,
        quantity: 5,
        price: const Money(160000),
        at: _t0,
      );
      ledger = fill.ledger;
      expect(ledger.balance, before + const Money(160000 * 5));
      expect(ledger.holdingOf('INFY')!.quantity, 15);
      expect(fill.order.realizedPnl, const Money((160000 - 150000) * 5));
    });

    test('average cost is unchanged by a partial sell', () {
      var ledger = _buy(Ledger.initial(), 'INFY', 20, 150000);
      final avgBefore = ledger.holdingOf('INFY')!.averageCost;
      ledger = _sell(ledger, 'INFY', 7, 170000);
      expect(ledger.holdingOf('INFY')!.averageCost, avgBefore);
    });

    test('selling the whole position removes the holding', () {
      var ledger = _buy(Ledger.initial(), 'ITC', 100, 42890);
      ledger = _sell(ledger, 'ITC', 100, 43000);
      expect(ledger.holdingOf('ITC'), isNull);
      expect(ledger.holdings, isEmpty);
    });

    test('selling more than held is rejected', () {
      final ledger = _buy(Ledger.initial(), 'LT', 5, 361015);
      expect(
        () => ledger.execute(
          symbol: 'LT',
          side: OrderSide.sell,
          quantity: 6,
          price: const Money(361015),
          at: _t0,
        ),
        throwsA(isA<OrderRejectedException>()),
      );
    });

    test('selling a stock never held is rejected', () {
      expect(
        () => Ledger.initial().execute(
          symbol: 'LT',
          side: OrderSide.sell,
          quantity: 1,
          price: const Money(361015),
          at: _t0,
        ),
        throwsA(isA<OrderRejectedException>()),
      );
    });

    test('a loss is recorded as negative realised P&L', () {
      final ledger = _buy(Ledger.initial(), 'SBIN', 10, 81255);
      final fill = ledger.execute(
        symbol: 'SBIN',
        side: OrderSide.sell,
        quantity: 10,
        price: const Money(80000),
        at: _t0,
      );
      expect(fill.order.realizedPnl, const Money((80000 - 81255) * 10));
      expect(fill.order.realizedPnl!.isNegative, isTrue);
    });
  });

  group('money never drifts', () {
    test('cost basis after many partial sells equals the exact remainder', () {
      // ₹333.33 x 7 does not divide evenly; rounding must not leak paise.
      var ledger = _buy(Ledger.initial(), 'AXISBANK', 7, 33333);
      final invested = ledger.holdingOf('AXISBANK')!.invested;
      expect(invested, const Money(233331));

      var proceeds = Money.zero;
      var realized = Money.zero;
      for (var i = 0; i < 7; i++) {
        final fill = ledger.execute(
          symbol: 'AXISBANK',
          side: OrderSide.sell,
          quantity: 1,
          price: const Money(33333),
          at: _t0,
        );
        ledger = fill.ledger;
        proceeds += fill.order.value;
        realized += fill.order.realizedPnl!;
      }
      expect(ledger.holdingOf('AXISBANK'), isNull);
      // sold at the buy price, so over the whole position P&L is exactly zero
      expect(realized, Money.zero);
      expect(proceeds, invested);
    });

    test('buy-then-sell round trip at the same price restores the balance', () {
      var ledger = _buy(Ledger.initial(), 'HDFCBANK', 13, 194575);
      ledger = _sell(ledger, 'HDFCBANK', 13, 194575);
      expect(ledger.balance, AppConfig.startingBalance);
    });

    test('1000 tiny orders accumulate exactly', () {
      var ledger = Ledger.initial();
      var expected = AppConfig.startingBalance;
      for (var i = 0; i < 1000; i++) {
        ledger = _buy(ledger, 'ITC', 1, 42890);
        expected -= const Money(42890);
      }
      expect(ledger.balance, expected);
      expect(ledger.holdingOf('ITC')!.invested, const Money(42890 * 1000));
    });
  });

  test('order history is capped but ids keep increasing', () {
    var ledger = Ledger.initial();
    for (var i = 0; i < AppConfig.maxStoredOrders + 5; i++) {
      ledger = _buy(ledger, 'ITC', 1, 5);
    }
    expect(ledger.orders, hasLength(AppConfig.maxStoredOrders));
    expect(
      ledger.orders.first.id,
      'ORD-${(AppConfig.maxStoredOrders + 5).toString().padLeft(6, '0')}',
    );
  });
}
