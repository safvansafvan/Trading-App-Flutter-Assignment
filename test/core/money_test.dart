import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app_flutter_assignment/core/extension/number_formate.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';

void main() {
  group('Money arithmetic is exact', () {
    test('0.1 + 0.2 == 0.3 (the classic double drift)', () {
      expect(const Money(10) + const Money(20), const Money(30));
      expect(
        0.1 + 0.2 == 0.3,
        isFalse,
        reason: 'doubles drift; Money must not',
      );
    });

    test('quantity x price never accumulates error', () {
      const price = Money(133260); // ₹1,332.60
      var total = Money.zero;
      for (var i = 0; i < 1000; i++) {
        total += price;
      }
      expect(total, price.times(1000));
      expect(total.format(), '₹13,32,600.00');
    });

    test('subtraction and negation', () {
      expect(const Money(500) - const Money(750), const Money(-250));
      expect(-const Money(500), const Money(-500));
    });
  });

  group('rounding', () {
    test('roundedDiv rounds half away from zero', () {
      expect(roundedDiv(5, 2), 3);
      expect(roundedDiv(-5, 2), -3);
      expect(roundedDiv(1, 3), 0);
      expect(roundedDiv(2, 3), 1);
      expect(roundedDiv(-2, 3), -1);
      expect(roundedDiv(10, 5), 2);
    });

    test('basisPointsOf', () {
      expect(const Money(123).basisPointsOf(const Money(10000)), 123);
      expect(const Money(-5).basisPointsOf(const Money(10000)), -5);
      expect(const Money(1).basisPointsOf(Money.zero), 0);
    });
  });

  group('formatting', () {
    test('Indian digit grouping', () {
      expect(const Money(0).format(), '₹0.00');
      expect(const Money(5).format(), '₹0.05');
      expect(const Money(99999).format(), '₹999.99');
      expect(const Money(100000).format(), '₹1,000.00');
      expect(const Money(123456789).format(), '₹12,34,567.89');
      expect(const Money(100000000).format(), '₹10,00,000.00');
    });

    test('sign handling', () {
      expect(const Money(-12345).format(), '-₹123.45');
      expect(const Money(12345).format(signed: true), '+₹123.45');
      expect(Money.zero.format(signed: true), '₹0.00');
      expect(const Money(12345).format(symbol: false), '123.45');
    });

    test('percent from basis points', () {
      expect(NumberFormate.percentFromBps(123), '1.23%');
      expect(NumberFormate.percentFromBps(-5), '-0.05%');
      expect(NumberFormate.percentFromBps(0, signed: true), '0.00%');
      expect(NumberFormate.percentFromBps(250, signed: true), '+2.50%');
    });
  });

  group('tryParse', () {
    test('accepts plain decimals up to two places', () {
      expect(Money.tryParse('10'), const Money(1000));
      expect(Money.tryParse('10.5'), const Money(1050));
      expect(Money.tryParse('10.05'), const Money(1005));
      expect(Money.tryParse(' 0.99 '), const Money(99));
    });

    test('rejects everything else instead of rounding', () {
      expect(Money.tryParse('10.555'), isNull);
      expect(Money.tryParse('-10'), isNull);
      expect(Money.tryParse('1e3'), isNull);
      expect(Money.tryParse(''), isNull);
      expect(Money.tryParse('abc'), isNull);
    });
  });
}
