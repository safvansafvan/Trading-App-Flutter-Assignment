import 'package:equatable/equatable.dart';

enum OrderError {
  /// Nothing typed yet. Not an error to show, but the order cannot be placed.
  empty,
  notANumber,
  fractional,
  negative,
  zero,
  tooLarge,
  priceUnavailable,
  insufficientBalance,
  insufficientHoldings,
}

/// Outcome of validating an order form.
class OrderValidation extends Equatable {
  const OrderValidation._({this.quantity, this.error, this.message});

  const OrderValidation.valid(int quantity) : this._(quantity: quantity);

  const OrderValidation.empty() : this._(error: OrderError.empty);

  const OrderValidation.invalid(
    OrderError error,
    String message, {
    int? quantity,
  }) : this._(error: error, message: message, quantity: quantity);

  /// The parsed whole-number quantity, when the text was a positive integer.
  /// Also set for balance / holdings failures, so the projected order value
  /// can still be shown next to the error.
  final int? quantity;
  final OrderError? error;

  /// Inline message for the user. `null` when valid or merely empty.
  final String? message;

  bool get isValid => error == null && quantity != null;

  @override
  List<Object?> get props => [quantity, error, message];
}

/// Thrown when an order that fails validation reaches execution.
class OrderRejectedException implements Exception {
  const OrderRejectedException(this.message);

  final String message;

  @override
  String toString() => 'OrderRejectedException: $message';
}
