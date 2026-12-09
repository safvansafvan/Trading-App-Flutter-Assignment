import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order_validation.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/usecases/validate_order.dart';

const _price = Money(100000); // ₹1,000.00
const _balance = Money(10000000); // ₹1,00,000.00 -> affords 100 shares

OrderValidation _buy(
  String text, {
  Money price = _price,
  Money balance = _balance,
}) {
  return ValidateOrder.validate(
    quantityText: text,
    side: OrderSide.buy,
    symbol: 'TCS',
    price: price,
    balance: balance,
    heldQuantity: 0,
  );
}

OrderValidation _sell(String text, {int held = 10}) {
  return ValidateOrder.validate(
    quantityText: text,
    side: OrderSide.sell,
    symbol: 'TCS',
    price: _price,
    balance: _balance,
    heldQuantity: held,
  );
}

void main() {
  group('quantity text', () {
    test('empty is not an error to show, but cannot be submitted', () {
      final v = _buy('');
      expect(v.error, OrderError.empty);
      expect(v.message, isNull);
      expect(v.isValid, isFalse);
      expect(_buy('   ').error, OrderError.empty);
    });

    test('a positive whole number is valid', () {
      final v = _buy('10');
      expect(v.isValid, isTrue);
      expect(v.quantity, 10);
      expect(v.message, isNull);
    });

    test('leading zeros and padding are tolerated', () {
      expect(_buy(' 007 ').quantity, 7);
    });

    test('fractional quantity is rejected', () {
      for (final text in ['1.5', '0.5', '.5', '2.', '3.0']) {
        final v = _buy(text);
        expect(v.error, OrderError.fractional, reason: text);
        expect(v.isValid, isFalse, reason: text);
        expect(v.message, 'Quantity must be a whole number');
      }
    });

    test('negative quantity is rejected', () {
      for (final text in ['-1', '-100', '-0', '-1.5']) {
        expect(_buy(text).error, OrderError.negative, reason: text);
        expect(_buy(text).isValid, isFalse, reason: text);
      }
    });

    test('zero quantity is rejected', () {
      for (final text in ['0', '00', '000']) {
        expect(_buy(text).error, OrderError.zero, reason: text);
        expect(_buy(text).isValid, isFalse, reason: text);
      }
    });

    test('non-numeric input is rejected', () {
      for (final text in ['abc', '1a', '--5', '.', '-', '1.2.3', '1e3', '१२']) {
        expect(_buy(text).error, OrderError.notANumber, reason: text);
        expect(_buy(text).isValid, isFalse, reason: text);
      }
    });

    test('absurdly long input cannot overflow', () {
      expect(_buy('99999999999999999999').error, OrderError.tooLarge);
      expect(_buy('0000000000000000000005').quantity, 5);
    });

    test('quantity above the per-order cap is rejected', () {
      final tooMany = (AppConfig.maxOrderQuantity + 1).toString();
      expect(
        _buy(tooMany, balance: const Money(1 << 50)).error,
        OrderError.tooLarge,
      );
      expect(
        _buy(
          AppConfig.maxOrderQuantity.toString(),
          price: const Money(5),
          balance: const Money(1 << 50),
        ).isValid,
        isTrue,
      );
    });
  });

  group('buy: balance check', () {
    test('order value equal to the balance is allowed (boundary)', () {
      expect(_buy('100').isValid, isTrue); // 100 x 1000 == 1,00,000
    });

    test('one share over the balance is blocked with a clear message', () {
      final v = _buy('101');
      expect(v.isValid, isFalse);
      expect(v.error, OrderError.insufficientBalance);
      expect(v.message, contains('Insufficient balance'));
      expect(v.message, contains('₹1,01,000.00'));
      expect(v.message, contains('₹1,00,000.00'));
      expect(v.message, contains('up to 100'));
      expect(v.quantity, 101, reason: 'order value can still be projected');
    });

    test('a single paisa short is still blocked (exact comparison)', () {
      expect(
        _buy(
          '1',
          price: const Money(10000001),
          balance: const Money(10000000),
        ).error,
        OrderError.insufficientBalance,
      );
      expect(
        _buy(
          '1',
          price: const Money(10000000),
          balance: const Money(10000000),
        ).isValid,
        isTrue,
      );
    });

    test(
      'a zero balance blocks everything and gives no affordability hint',
      () {
        final v = _buy('1', balance: Money.zero);
        expect(v.error, OrderError.insufficientBalance);
        expect(v.message, isNot(contains('afford up to')));
      },
    );

    test('decimal prices are compared exactly', () {
      // 3 x ₹33.33 = ₹99.99 fits ₹99.99 exactly
      expect(
        _buy('3', price: const Money(3333), balance: const Money(9999)).isValid,
        isTrue,
      );
      expect(
        _buy('3', price: const Money(3334), balance: const Money(9999)).isValid,
        isFalse,
      );
    });
  });

  group('sell: holdings check', () {
    test('selling exactly what is held is allowed', () {
      expect(_sell('10').isValid, isTrue);
    });

    test('selling more than held is blocked', () {
      final v = _sell('11');
      expect(v.isValid, isFalse);
      expect(v.error, OrderError.insufficientHoldings);
      expect(v.message, contains('hold only 10 shares'));
    });

    test('selling with nothing held explains why', () {
      final v = _sell('1', held: 0);
      expect(v.error, OrderError.insufficientHoldings);
      expect(v.message, "You don't hold any TCS to sell.");
    });

    test('singular wording for one share', () {
      expect(_sell('2', held: 1).message, contains('1 share of'));
    });

    test('sell is not limited by wallet balance', () {
      final v = ValidateOrder.validate(
        quantityText: '10',
        side: OrderSide.sell,
        symbol: 'TCS',
        price: _price,
        balance: Money.zero,
        heldQuantity: 10,
      );
      expect(v.isValid, isTrue);
    });
  });

  test('missing price blocks the order but still reports the quantity', () {
    final v = ValidateOrder.validate(
      quantityText: '5',
      side: OrderSide.buy,
      symbol: 'TCS',
      price: null,
      balance: _balance,
      heldQuantity: 0,
    );
    expect(v.error, OrderError.priceUnavailable);
    expect(v.isValid, isFalse);
    expect(v.quantity, 5);
  });
}
