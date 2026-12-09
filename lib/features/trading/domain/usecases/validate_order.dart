import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/extension/number_formate.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order_validation.dart';

/// The single definition of what a valid order is.
///
/// The ticket form calls [validate] on every keystroke and every price tick;
/// the ledger calls [validateQuantity] again at execution time against the
/// real price. Both go through the same rules, so what the form allows is
/// exactly what the engine accepts.
class ValidateOrder {
  ValidateOrder._();

  /// Validates raw text typed into the quantity field.
  static OrderValidation validate({
    required String quantityText,
    required OrderSide side,
    required String symbol,
    required Money? price,
    required Money balance,
    required int heldQuantity,
  }) {
    final text = quantityText.trim();
    if (text.isEmpty) return const OrderValidation.empty();

    final looksNumeric =
        RegExp(r'^-?\d*\.?\d*$').hasMatch(text) && RegExp(r'\d').hasMatch(text);
    if (!looksNumeric) {
      return const OrderValidation.invalid(
        OrderError.notANumber,
        'Enter a valid quantity',
      );
    }
    if (text.startsWith('-')) {
      return const OrderValidation.invalid(
        OrderError.negative,
        'Quantity cannot be negative',
      );
    }
    if (text.contains('.')) {
      return const OrderValidation.invalid(
        OrderError.fractional,
        'Quantity must be a whole number',
      );
    }

    // Strip leading zeros so "007" is 7 and very long input cannot overflow.
    final digits = text.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (digits.length > 7) return _tooLarge();
    return validateQuantity(
      quantity: int.parse(digits),
      side: side,
      symbol: symbol,
      price: price,
      balance: balance,
      heldQuantity: heldQuantity,
    );
  }

  /// Validates an already-parsed quantity against price, balance and holdings.
  static OrderValidation validateQuantity({
    required int quantity,
    required OrderSide side,
    required String symbol,
    required Money? price,
    required Money balance,
    required int heldQuantity,
  }) {
    if (quantity < 0) {
      return const OrderValidation.invalid(
        OrderError.negative,
        'Quantity cannot be negative',
      );
    }
    if (quantity == 0) {
      return const OrderValidation.invalid(
        OrderError.zero,
        'Quantity must be at least 1',
      );
    }
    if (quantity > AppConfig.maxOrderQuantity) return _tooLarge();

    if (price == null || !price.isPositive) {
      return OrderValidation.invalid(
        OrderError.priceUnavailable,
        'Live price unavailable for $symbol. Try again in a moment.',
        quantity: quantity,
      );
    }

    switch (side) {
      case OrderSide.buy:
        final value = price.times(quantity);
        if (value > balance) {
          final affordable = balance.paise ~/ price.paise;
          final hint = affordable > 0
              ? ' You can afford up to ${NumberFormate.indianGrouping(affordable)}.'
              : '';
          return OrderValidation.invalid(
            OrderError.insufficientBalance,
            'Insufficient balance: order value ${value.format()} '
            'exceeds available ${balance.format()}.$hint',
            quantity: quantity,
          );
        }
      case OrderSide.sell:
        if (quantity > heldQuantity) {
          return OrderValidation.invalid(
            OrderError.insufficientHoldings,
            heldQuantity == 0
                ? "You don't hold any $symbol to sell."
                : 'You hold only ${NumberFormate.indianGrouping(heldQuantity)} '
                      'share${heldQuantity == 1 ? '' : 's'} of $symbol.',
            quantity: quantity,
          );
        }
    }
    return OrderValidation.valid(quantity);
  }

  static OrderValidation _tooLarge() => OrderValidation.invalid(
    OrderError.tooLarge,
    'Maximum quantity per order is '
    '${NumberFormate.indianGrouping(AppConfig.maxOrderQuantity)}',
  );
}
