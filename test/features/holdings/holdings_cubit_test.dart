import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/cubit/holdings_cubit.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/trading_fixture.dart';

void main() {
  late TestMarket market;
  late TradingFixture fx;
  late HoldingsCubit cubit;

  Future<void> open() async {
    market = TestMarket(rate: 50);
    fx = await TradingFixture.boot();
    cubit = HoldingsCubit(trading: fx.repository, market: market.repository);
    addTearDown(cubit.close);
  }

  /// Lets stream events reach the cubit.
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  /// Buys or sells at the live price, exactly as the ticket would.
  Future<void> trade(String symbol, OrderSide side, int quantity) async {
    final response = await fx.repository.placeOrder(
      symbol: symbol,
      side: side,
      quantity: quantity,
      price: market.repository.quoteOf(symbol)!.ltp,
    );
    expect(response.isSuccess, isTrue, reason: '${response.message}');
    await settle();
  }

  group('portfolio', () {
    test('starts empty on a fresh account', () async {
      await open();
      expect(cubit.state.isEmpty, isTrue);
      expect(cubit.state.summary.invested, Money.zero);
      expect(cubit.state.summary.pnl, Money.zero);
      expect(cubit.state.sortField, HoldingSortField.pnl);
      expect(cubit.state.ascending, isFalse, reason: 'P&L descending');
    });

    test('a buy appears with its quantity and cost', () async {
      await open();
      final price = market.repository.quoteOf('TCS')!.ltp;
      await trade('TCS', OrderSide.buy, 12);

      final row = cubit.state.positionOf('TCS')!;
      expect(row.quantity, 12);
      expect(row.averageCost, price);
      expect(row.invested, price.times(12));
      expect(row.pnl, Money.zero, reason: 'bought at the live price');
    });

    test('buying more updates quantity and the average cost', () async {
      await open();
      await trade('INFY', OrderSide.buy, 10);
      final first = market.repository.quoteOf('INFY')!.ltp;

      market.advance(const Duration(seconds: 3));
      await settle();
      await trade('INFY', OrderSide.buy, 10);
      final second = market.repository.quoteOf('INFY')!.ltp;

      final row = cubit.state.positionOf('INFY')!;
      expect(row.quantity, 20);
      expect(row.invested, first.times(10) + second.times(10));
      expect(cubit.state.positions.length, 1, reason: 'one row per stock');
    });

    test('selling part keeps the holding at the same average cost', () async {
      await open();
      await trade('ITC', OrderSide.buy, 100);
      final before = cubit.state.positionOf('ITC')!;
      await trade('ITC', OrderSide.sell, 40);

      final after = cubit.state.positionOf('ITC')!;
      expect(after.quantity, 60);
      expect(after.averageCost, before.averageCost);
    });

    test('selling everything removes the holding', () async {
      await open();
      await trade('SBIN', OrderSide.buy, 5);
      expect(cubit.state.symbols, ['SBIN']);
      await trade('SBIN', OrderSide.sell, 5);
      expect(cubit.state.isEmpty, isTrue);
      expect(cubit.state.summary.invested, Money.zero);
    });
  });

  group('live prices', () {
    test('rows and totals follow the feed', () async {
      await open();
      await trade('RELIANCE', OrderSide.buy, 10);
      await trade('LT', OrderSide.buy, 5);
      final seen = <Money>{};

      for (var i = 0; i < 40; i++) {
        market.advance(const Duration(milliseconds: 250));
        await settle();
        for (final row in cubit.state.positions) {
          expect(row.ltp, market.repository.snapshot[row.symbol]!.ltp);
        }
        seen.add(cubit.state.summary.currentValue);
      }
      expect(seen.length, greaterThan(3), reason: 'values really moved');
    });

    test('summary equals the sum of the rows after every update', () async {
      await open();
      for (final symbol in [
        'RELIANCE',
        'TCS',
        'INFY',
        'HDFCBANK',
        'ICICIBANK',
        'SBIN',
        'ITC',
        'LT',
        'BHARTIARTL',
        'AXISBANK',
      ]) {
        await trade(symbol, OrderSide.buy, 3);
      }
      expect(cubit.state.positions.length, 10);

      for (var i = 0; i < 60; i++) {
        market.advance(const Duration(milliseconds: 150));
        await settle();
        final state = cubit.state;
        var invested = Money.zero;
        var value = Money.zero;
        var pnl = Money.zero;
        for (final row in state.positions) {
          invested += row.invested;
          value += row.currentValue;
          pnl += row.pnl;
        }
        expect(state.summary.invested, invested, reason: 'tick $i');
        expect(state.summary.currentValue, value, reason: 'tick $i');
        expect(state.summary.pnl, pnl, reason: 'tick $i');
      }
    });

    test('stays in P&L order as prices move', () async {
      await open();
      for (final symbol in ['TCS', 'INFY', 'SBIN', 'LT']) {
        await trade(symbol, OrderSide.buy, 10);
      }
      for (var i = 0; i < 60; i++) {
        market.advance(const Duration(milliseconds: 200));
        await settle();
        final pnls = [for (final row in cubit.state.positions) row.pnl.paise];
        expect(
          pnls,
          [...pnls]..sort((a, b) => b.compareTo(a)),
          reason: 'descending at tick $i',
        );
      }
    });

    test('does not emit when nothing changed', () async {
      await open();
      await trade('TCS', OrderSide.buy, 1);
      final emitted = <Object>[];
      final sub = cubit.stream.listen(emitted.add);
      addTearDown(sub.cancel);

      market.datasource.publish(); // nothing moved since the last publish
      await settle();
      expect(emitted, isEmpty);
    });
  });

  group('sorting', () {
    Future<void> holdFour() async {
      await open();
      for (final symbol in ['TCS', 'INFY', 'SBIN', 'LT']) {
        await trade(symbol, OrderSide.buy, 10);
      }
      market.advance(const Duration(seconds: 5));
      await settle();
    }

    test('by symbol is A to Z first', () async {
      await holdFour();
      cubit.sortBy(HoldingSortField.symbol);
      expect(cubit.state.symbols, ['INFY', 'LT', 'SBIN', 'TCS']);
      expect(cubit.state.ascending, isTrue);
    });

    test('tapping the active field again flips the direction', () async {
      await holdFour();
      cubit.sortBy(HoldingSortField.symbol);
      cubit.sortBy(HoldingSortField.symbol);
      expect(cubit.state.symbols, ['TCS', 'SBIN', 'LT', 'INFY']);
      expect(cubit.state.ascending, isFalse);
    });

    test('by current value is largest first', () async {
      await holdFour();
      cubit.sortBy(HoldingSortField.currentValue);
      final values = [
        for (final row in cubit.state.positions) row.currentValue.paise,
      ];
      expect(values, [...values]..sort((a, b) => b.compareTo(a)));
    });

    test(
      'switching fields starts from the new field\'s own direction',
      () async {
        await holdFour();
        cubit.sortBy(HoldingSortField.symbol); // ascending
        cubit.sortBy(HoldingSortField.pnl); // back to descending
        expect(cubit.state.sortField, HoldingSortField.pnl);
        expect(cubit.state.ascending, isFalse);
      },
    );

    test('the chosen sort survives price ticks', () async {
      await holdFour();
      cubit.sortBy(HoldingSortField.symbol);
      for (var i = 0; i < 20; i++) {
        market.advance(const Duration(milliseconds: 200));
        await settle();
      }
      expect(cubit.state.sortField, HoldingSortField.symbol);
      expect(cubit.state.symbols, ['INFY', 'LT', 'SBIN', 'TCS']);
    });
  });

  group('restart', () {
    test('holdings come back from disk', () async {
      await open();
      await trade('AXISBANK', OrderSide.buy, 7);

      final restarted = await TradingFixture.restart();
      final reopened = HoldingsCubit(
        trading: restarted.repository,
        market: market.repository,
      );
      addTearDown(reopened.close);

      final row = reopened.state.positionOf('AXISBANK')!;
      expect(row.quantity, 7);
      expect(row.invested, cubit.state.positionOf('AXISBANK')!.invested);
    });
  });
}
