import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/constants/app_key.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';

import '../../helpers/trading_fixture.dart';

void main() {
  test(
    'a new install starts with the starting balance and nothing else',
    () async {
      final fx = await TradingFixture.boot();
      expect(fx.repository.ledger.balance, AppConfig.startingBalance);
      expect(fx.repository.ledger.holdings, isEmpty);
      expect(fx.repository.ledger.orders, isEmpty);
    },
  );

  test('wallet, holdings and order history survive an app restart', () async {
    final fx = await TradingFixture.boot();
    await fx.repository.placeOrder(
      symbol: 'RELIANCE',
      side: OrderSide.buy,
      quantity: 10,
      price: const Money(134260),
    );
    await fx.repository.placeOrder(
      symbol: 'TCS',
      side: OrderSide.buy,
      quantity: 3,
      price: const Money(321545),
    );
    await fx.repository.placeOrder(
      symbol: 'RELIANCE',
      side: OrderSide.sell,
      quantity: 4,
      price: const Money(135000),
    );
    final before = fx.repository.ledger;

    final after = (await TradingFixture.restart()).repository.ledger;
    expect(after, before);
    expect(after.holdingOf('RELIANCE')!.quantity, 6);
    expect(after.holdingOf('TCS')!.quantity, 3);
    expect(after.orders, hasLength(3));
    expect(after.orders.first.side, OrderSide.sell, reason: 'newest first');
    expect(after.orders.first.realizedPnl, const Money((135000 - 134260) * 4));
  });

  test('a rejected order changes nothing and writes nothing', () async {
    final fx = await TradingFixture.boot();
    final result = await fx.repository.placeOrder(
      symbol: 'TCS',
      side: OrderSide.sell,
      quantity: 1,
      price: const Money(321545),
    );
    expect(result.hasError, isTrue);
    expect(result.message, contains("don't hold"));
    expect(fx.repository.ledger.orders, isEmpty);
    expect(fx.datasource.writes, 0);
  });

  test(
    'if saving fails the order is NOT applied (memory never diverges from disk)',
    () async {
      final fx = await TradingFixture.boot();
      fx.datasource.failWrites = true;
      final result = await fx.repository.placeOrder(
        symbol: 'TCS',
        side: OrderSide.buy,
        quantity: 1,
        price: const Money(321545),
      );
      expect(result.hasError, isTrue);
      expect(fx.repository.ledger.balance, AppConfig.startingBalance);
      expect(fx.repository.ledger.holdings, isEmpty);
      expect(fx.repository.ledger.orders, isEmpty);

      fx.datasource.failWrites = false;
      final retry = await fx.repository.placeOrder(
        symbol: 'TCS',
        side: OrderSide.buy,
        quantity: 1,
        price: const Money(321545),
      );
      expect(retry.isSuccess, isTrue);
      expect(
        retry.data!.id,
        'ORD-000001',
        reason: 'a failed attempt must not burn an order number',
      );
    },
  );

  test(
    'two simultaneous orders are serialised: the second sees the first',
    () async {
      final fx = await TradingFixture.boot();
      // each order costs 60 % of the wallet; only one can possibly succeed
      final price = Money(AppConfig.startingBalance.paise * 6 ~/ 10);
      final results = await Future.wait([
        fx.repository.placeOrder(
          symbol: 'TCS',
          side: OrderSide.buy,
          quantity: 1,
          price: price,
        ),
        fx.repository.placeOrder(
          symbol: 'INFY',
          side: OrderSide.buy,
          quantity: 1,
          price: price,
        ),
      ]);
      expect(results.where((r) => r.isSuccess), hasLength(1));
      expect(
        results.where((r) => r.hasError).single.message,
        contains('Insufficient balance'),
      );
      expect(fx.repository.ledger.orders, hasLength(1));
      expect(fx.repository.ledger.balance, AppConfig.startingBalance - price);
    },
  );

  test('rapid-fire double tap on the same order cannot double-spend', () async {
    final fx = await TradingFixture.boot();
    final price = Money(AppConfig.startingBalance.paise ~/ 2 + 1);
    final futures = List.generate(
      5,
      (_) => fx.repository.placeOrder(
        symbol: 'TCS',
        side: OrderSide.buy,
        quantity: 1,
        price: price,
      ),
    );
    final results = await Future.wait(futures);
    expect(results.where((r) => r.isSuccess), hasLength(1));
    expect(fx.repository.ledger.balance.isNegative, isFalse);
  });

  test('the ledger stream emits after each successful order only', () async {
    final fx = await TradingFixture.boot();
    final emitted = <int>[];
    final sub = fx.repository.ledgerStream.listen(
      (l) => emitted.add(l.orders.length),
    );
    await fx.repository.placeOrder(
      symbol: 'TCS',
      side: OrderSide.buy,
      quantity: 1,
      price: const Money(100),
    );
    await fx.repository.placeOrder(
      symbol: 'TCS',
      side: OrderSide.sell,
      quantity: 9,
      price: const Money(100),
    );
    await fx.repository.placeOrder(
      symbol: 'TCS',
      side: OrderSide.buy,
      quantity: 1,
      price: const Money(100),
    );
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();
    expect(emitted, [1, 2]);
  });

  test(
    'corrupt saved data falls back to a fresh account instead of crashing',
    () async {
      final fx = await TradingFixture.boot({
        AppKey.ledger: '{"balance": "oops"',
      });
      expect(fx.repository.ledger.balance, AppConfig.startingBalance);
    },
  );

  test(
    'reset restores the starting balance and clears everything, persistently',
    () async {
      final fx = await TradingFixture.boot();
      await fx.repository.placeOrder(
        symbol: 'TCS',
        side: OrderSide.buy,
        quantity: 5,
        price: const Money(321545),
      );
      expect((await fx.repository.reset()).isSuccess, isTrue);

      for (final repo in [
        fx.repository,
        (await TradingFixture.restart()).repository,
      ]) {
        expect(repo.ledger.balance, AppConfig.startingBalance);
        expect(repo.ledger.holdings, isEmpty);
        expect(repo.ledger.orders, isEmpty);
      }
    },
  );
}
