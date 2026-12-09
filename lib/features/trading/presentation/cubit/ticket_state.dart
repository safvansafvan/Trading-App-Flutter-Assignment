import 'package:equatable/equatable.dart';
import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/quote.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order_validation.dart';

class TicketState extends Equatable {
  const TicketState({
    required this.symbol,
    required this.stockName,
    required this.side,
    required this.quantityText,
    required this.quote,
    required this.balance,
    required this.heldQuantity,
    required this.averageCost,
    required this.validation,
    this.status = StateStatus.initial,
    this.placedOrder,
    this.submitError,
  });

  final String symbol;
  final String stockName;
  final OrderSide side;

  /// Raw text of the quantity field.
  final String quantityText;

  /// Live quote; `null` only if the feed has no price for the symbol.
  final Quote? quote;
  final Money balance;
  final int heldQuantity;

  /// Average cost of the shares held (for the sell side summary).
  final Money? averageCost;
  final OrderValidation validation;

  /// `loading` while an order is being placed.
  final StateStatus status;

  /// Set once the order was filled; the screen navigates to the confirmation.
  final Order? placedOrder;

  /// Failure reported by the engine at submit time (not a form error).
  final String? submitError;

  Money? get ltp => quote?.ltp;

  bool get isSubmitting => status == StateStatus.loading;

  /// Projected value of the order: `quantity × live LTP`. Shown whenever the
  /// quantity is a valid number, even if the order is not affordable, so the
  /// user can see *why* it is rejected.
  Money? get orderValue {
    final qty = validation.quantity;
    final price = ltp;
    if (qty == null || price == null) return null;
    return price.times(qty);
  }

  bool get canSubmit =>
      validation.isValid && !isSubmitting && placedOrder == null;

  /// Largest quantity the user could order right now.
  int get maxQuantity {
    const cap = AppConfig.maxOrderQuantity;
    switch (side) {
      case OrderSide.buy:
        final price = ltp;
        if (price == null || !price.isPositive) return 0;
        final affordable = balance.paise ~/ price.paise;
        return affordable > cap ? cap : affordable;
      case OrderSide.sell:
        return heldQuantity > cap ? cap : heldQuantity;
    }
  }

  TicketState copyWith({
    OrderSide? side,
    String? quantityText,
    Quote? quote,
    Money? balance,
    int? heldQuantity,
    Money? averageCost,
    OrderValidation? validation,
    StateStatus? status,
    Order? placedOrder,
    String? submitError,
    bool clearSubmitError = false,
  }) {
    return TicketState(
      symbol: symbol,
      stockName: stockName,
      side: side ?? this.side,
      quantityText: quantityText ?? this.quantityText,
      quote: quote ?? this.quote,
      balance: balance ?? this.balance,
      heldQuantity: heldQuantity ?? this.heldQuantity,
      averageCost: averageCost ?? this.averageCost,
      validation: validation ?? this.validation,
      status: status ?? this.status,
      placedOrder: placedOrder ?? this.placedOrder,
      submitError: clearSubmitError ? null : (submitError ?? this.submitError),
    );
  }

  @override
  List<Object?> get props => [
    symbol,
    stockName,
    side,
    quantityText,
    quote,
    balance,
    heldQuantity,
    averageCost,
    validation,
    status,
    placedOrder,
    submitError,
  ];
}
