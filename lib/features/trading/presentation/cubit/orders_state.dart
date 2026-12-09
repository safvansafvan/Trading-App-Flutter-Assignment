import 'package:equatable/equatable.dart';
import 'package:trading_app_flutter_assignment/core/utils/model/ui_message.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order.dart';

class OrdersState extends Equatable {
  const OrdersState({
    required this.balance,
    required this.orders,
    this.isResetting = false,
    this.message,
  });

  final Money balance;

  /// Newest first.
  final List<Order> orders;
  final bool isResetting;

  /// One-shot feedback for the UI.
  final UiMessage? message;

  OrdersState copyWith({
    Money? balance,
    List<Order>? orders,
    bool? isResetting,
    UiMessage? message,
  }) {
    return OrdersState(
      balance: balance ?? this.balance,
      orders: orders ?? this.orders,
      isResetting: isResetting ?? this.isResetting,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [balance, orders, isResetting, message];
}
