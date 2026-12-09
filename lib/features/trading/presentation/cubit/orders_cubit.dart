import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/utils/model/response_model.dart';
import 'package:trading_app_flutter_assignment/core/utils/model/ui_message.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/ledger.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/repository/trading_repository.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/orders_state.dart';

/// Wallet balance and order history, kept in sync with the account.
class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit({required TradingRepository repository})
    : _repository = repository,
      super(
        OrdersState(
          balance: repository.ledger.balance,
          orders: repository.ledger.orders,
        ),
      ) {
    _subscription = repository.ledgerStream.listen(_onLedger);
  }

  final TradingRepository _repository;
  late final StreamSubscription<Ledger> _subscription;

  void _onLedger(Ledger ledger) {
    emit(state.copyWith(balance: ledger.balance, orders: ledger.orders));
  }

  /// Clears holdings and orders and restores the starting balance.
  Future<void> resetAccount() async {
    if (state.isResetting) return;
    emit(state.copyWith(isResetting: true));
    final result = await _repository.reset();
    if (isClosed) return;
    emit(
      state.copyWith(
        isResetting: false,
        message: result.isSuccess
            ? UiMessage.info('Account reset to the starting balance')
            : UiMessage.error(
                result.message ?? ResponseModel.genericErrorMessage,
              ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
