import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order_validation.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/usecases/place_order.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/usecases/validate_order.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/ticket_cubit.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/trading_fixture.dart';

void main() {
  late TestMarket market;
  late TradingFixture fx;
  late TicketCubit cubit;

  Future<void> open({
    String symbol = 'RELIANCE',
    OrderSide side = OrderSide.buy,
  }) async {
    market = TestMarket(rate: 50);
    fx = await TradingFixture.boot();
    cubit = TicketCubit(
      symbol: symbol,
      side: side,
      market: market.repository,
      trading: fx.repository,
      placeOrder: PlaceOrder(market: market.repository, trading: fx.repository),
    );
    addTearDown(cubit.close);
  }

  /// Lets stream events reach the cubit.
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  group('opening the ticket', () {
    test(
      'is pre-filled with the stock, its live price and the wallet',
      () async {
        await open(symbol: 'INFY');
        expect(cubit.state.symbol, 'INFY');
        expect(cubit.state.stockName, 'Infosys');
        expect(cubit.state.ltp, market.repository.quoteOf('INFY')!.ltp);
        expect(cubit.state.balance, fx.repository.ledger.balance);
        expect(cubit.state.side, OrderSide.buy);
        expect(cubit.state.canSubmit, isFalse, reason: 'no quantity yet');
      },
    );

    test('can open straight on the sell side', () async {
      await open(side: OrderSide.sell);
      expect(cubit.state.side, OrderSide.sell);
    });
  });

  group('live price while the form is open', () {
    test('the price and projected order value follow every tick', () async {
      await open();
      cubit.quantityChanged('10');
      final seen = <Money>{};
      for (var i = 0; i < 40; i++) {
        market.advance(const Duration(milliseconds: 200));
        await settle();
        final state = cubit.state;
        expect(state.ltp, market.repository.snapshot['RELIANCE']!.ltp);
        expect(
          state.orderValue,
          state.ltp!.times(10),
          reason: 'qty x live LTP',
        );
        seen.add(state.ltp!);
      }
      expect(seen.length, greaterThan(3), reason: 'the price really moved');
    });

    test('validation is re-run on each tick against the current LTP', () async {
      await open();
      cubit.quantityChanged('25');
      for (var i = 0; i < 25; i++) {
        market.advance(const Duration(milliseconds: 200));
        await settle();
        final expected = ValidateOrder.validate(
          quantityText: '25',
          side: OrderSide.buy,
          symbol: 'RELIANCE',
          price: cubit.state.ltp,
          balance: cubit.state.balance,
          heldQuantity: 0,
        );
        expect(cubit.state.validation, expected);
      }
    });

    test(
      'an order that was affordable becomes blocked if the price rises',
      () async {
        await open();
        // Spend until only just enough remains for 10 shares at today's price.
        final ltp = cubit.state.ltp!;
        await fx.repository.placeOrder(
          symbol: 'TCS',
          side: OrderSide.buy,
          quantity: 1,
          price: fx.repository.ledger.balance - ltp.times(10),
        );
        await settle();
        cubit.quantityChanged('10');
        expect(cubit.state.canSubmit, isTrue);

        // price moves up by one tick -> 10 shares are now 50 paise too dear
        var blocked = false;
        for (var i = 0; i < 400 && !blocked; i++) {
          market.advance(const Duration(milliseconds: 100));
          await settle();
          if (cubit.state.ltp! > ltp) {
            blocked = true;
            expect(cubit.state.canSubmit, isFalse);
            expect(
              cubit.state.validation.error,
              OrderError.insufficientBalance,
            );
            expect(
              cubit.state.validation.message,
              contains('Insufficient balance'),
            );
          }
        }
        expect(
          blocked,
          isTrue,
          reason: 'price should have risen at least once',
        );
      },
    );
  });

  group('inline validation', () {
    test('each invalid quantity blocks submit', () async {
      await open();
      for (final text in ['', '0', '-3', '2.5', 'abc']) {
        cubit.quantityChanged(text);
        expect(cubit.state.canSubmit, isFalse, reason: '"$text"');
      }
      cubit.quantityChanged('3');
      expect(cubit.state.canSubmit, isTrue);
    });

    test('a value above the wallet is blocked with a clear message', () async {
      await open();
      cubit.quantityChanged('99999');
      expect(cubit.state.canSubmit, isFalse);
      expect(cubit.state.validation.message, contains('Insufficient balance'));
      expect(
        cubit.state.orderValue,
        isNotNull,
        reason: 'value still projected',
      );
    });

    test('selling something not held is blocked', () async {
      await open(side: OrderSide.sell);
      cubit.quantityChanged('1');
      expect(cubit.state.canSubmit, isFalse);
      expect(cubit.state.validation.error, OrderError.insufficientHoldings);
    });

    test('switching side re-validates the same quantity', () async {
      await open();
      cubit.quantityChanged('5');
      expect(cubit.state.canSubmit, isTrue);
      cubit.sideChanged(OrderSide.sell);
      expect(cubit.state.canSubmit, isFalse);
      cubit.sideChanged(OrderSide.buy);
      expect(cubit.state.canSubmit, isTrue);
    });
  });

  group('shortcuts', () {
    test('steppers never go below 1 or above the cap', () async {
      await open();
      cubit.adjustQuantity(-1);
      expect(cubit.state.quantityText, '1');
      cubit.adjustQuantity(1);
      cubit.adjustQuantity(1);
      expect(cubit.state.quantityText, '3');
      cubit.adjustQuantity(-10);
      expect(cubit.state.quantityText, '1');
    });

    test(
      'max fills the largest affordable quantity, and it is valid',
      () async {
        await open();
        cubit.fillMax();
        final qty = int.parse(cubit.state.quantityText);
        expect(qty, cubit.state.balance.paise ~/ cubit.state.ltp!.paise);
        expect(cubit.state.canSubmit, isTrue);
        cubit.adjustQuantity(1);
        expect(cubit.state.canSubmit, isFalse, reason: 'one more is too many');
      },
    );
  });

  group('submitting', () {
    test(
      'executes at the LTP of the moment of submission, not the displayed one',
      () async {
        await open();
        cubit.quantityChanged('10');

        // Move the live book without publishing: the UI price is now stale.
        for (var i = 0; i < 4; i++) {
          market.datasource.advance(const Duration(milliseconds: 20));
        }
        final live = market.repository.quoteOf('RELIANCE')!.ltp;
        expect(
          live,
          isNot(cubit.state.ltp),
          reason: 'precondition: UI is stale',
        );

        await cubit.submit();
        final order = cubit.state.placedOrder!;
        expect(order.price, live, reason: 'filled at the true LTP');
        expect(order.value, live.times(10));
      },
    );

    test('a buy deducts qty x LTP and creates a holding', () async {
      await open();
      final before = fx.repository.ledger.balance;
      cubit.quantityChanged('7');
      await cubit.submit();

      final order = cubit.state.placedOrder!;
      expect(cubit.state.status, StateStatus.completed);
      expect(fx.repository.ledger.balance, before - order.price.times(7));
      expect(fx.repository.ledger.holdingOf('RELIANCE')!.quantity, 7);
      expect(
        fx.repository.ledger.holdingOf('RELIANCE')!.invested,
        order.price.times(7),
      );
    });

    test('a sell reduces the holding and credits the wallet', () async {
      await open();
      cubit.quantityChanged('10');
      await cubit.submit();
      final balanceAfterBuy = fx.repository.ledger.balance;

      // a fresh ticket on the sell side
      final sell = TicketCubit(
        symbol: 'RELIANCE',
        side: OrderSide.sell,
        market: market.repository,
        trading: fx.repository,
        placeOrder: PlaceOrder(
          market: market.repository,
          trading: fx.repository,
        ),
      );
      addTearDown(sell.close);
      expect(sell.state.heldQuantity, 10);
      sell.quantityChanged('4');
      await sell.submit();

      expect(fx.repository.ledger.holdingOf('RELIANCE')!.quantity, 6);
      expect(
        fx.repository.ledger.balance,
        balanceAfterBuy + sell.state.placedOrder!.price.times(4),
      );
    });

    test('a double tap places exactly one order', () async {
      await open();
      cubit.quantityChanged('2');
      await Future.wait([cubit.submit(), cubit.submit(), cubit.submit()]);
      expect(fx.repository.ledger.orders, hasLength(1));
    });

    test(
      'an engine-side rejection is shown as a submit error and nothing changes',
      () async {
        await open();
        cubit.quantityChanged('5');
        // wallet drained by another order between validation and submit
        await fx.repository.placeOrder(
          symbol: 'TCS',
          side: OrderSide.buy,
          quantity: 1,
          price: fx.repository.ledger.balance,
        );
        await cubit.submit();
        expect(cubit.state.placedOrder, isNull);
        expect(cubit.state.submitError, contains('Insufficient balance'));
        expect(fx.repository.ledger.orders, hasLength(1));
      },
    );

    test('a save failure is reported and the wallet is untouched', () async {
      await open();
      cubit.quantityChanged('2');
      final before = fx.repository.ledger;
      fx.datasource.failWrites = true;
      await cubit.submit();
      expect(cubit.state.placedOrder, isNull);
      expect(cubit.state.submitError, isNotNull);
      expect(fx.repository.ledger, before);
      expect(cubit.state.isSubmitting, isFalse, reason: 'user can retry');
    });
  });
}
