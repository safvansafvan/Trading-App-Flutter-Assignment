import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/quote.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/repository/market_repository.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/ledger.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order_validation.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/repository/trading_repository.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/usecases/place_order.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/usecases/validate_order.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/ticket_state.dart';

/// State of one open Buy/Sell ticket.
///
/// The cubit listens to the live feed for its symbol and to the account, and
/// re-validates on every change, so the displayed price, the projected order
/// value and the inline error always describe the *current* LTP and balance,
/// not the ones from when the form was opened.
class TicketCubit extends Cubit<TicketState> {
  TicketCubit({
    required String symbol,
    OrderSide side = OrderSide.buy,
    required MarketRepository market,
    required TradingRepository trading,
    required PlaceOrder placeOrder,
  }) : _placeOrder = placeOrder,
       super(_initialState(symbol, side, market, trading)) {
    _marketSub = market.quotesStream.listen((quotes) {
      final quote = quotes[symbol];
      if (quote != null && quote != state.quote) {
        emit(_validated(state.copyWith(quote: quote)));
      }
    });
    _ledgerSub = trading.ledgerStream.listen(
      (ledger) => emit(_validated(_withAccount(state, ledger))),
    );
  }

  final PlaceOrder _placeOrder;
  late final StreamSubscription<Map<String, Quote>> _marketSub;
  late final StreamSubscription<Ledger> _ledgerSub;

  static TicketState _initialState(
    String symbol,
    OrderSide side,
    MarketRepository market,
    TradingRepository trading,
  ) {
    final stock = market.stocks.where((s) => s.symbol == symbol).firstOrNull;
    final ledger = trading.ledger;
    final holding = ledger.holdingOf(symbol);
    return _validated(
      TicketState(
        symbol: symbol,
        stockName: stock?.name ?? symbol,
        side: side,
        quantityText: '',
        quote: market.quoteOf(symbol),
        balance: ledger.balance,
        heldQuantity: holding?.quantity ?? 0,
        averageCost: holding?.averageCost,
        validation: const OrderValidation.empty(),
      ),
    );
  }

  static TicketState _withAccount(TicketState state, Ledger ledger) {
    final holding = ledger.holdingOf(state.symbol);
    return state.copyWith(
      balance: ledger.balance,
      heldQuantity: holding?.quantity ?? 0,
      averageCost: holding?.averageCost,
    );
  }

  static TicketState _validated(TicketState state) {
    return state.copyWith(
      validation: ValidateOrder.validate(
        quantityText: state.quantityText,
        side: state.side,
        symbol: state.symbol,
        price: state.ltp,
        balance: state.balance,
        heldQuantity: state.heldQuantity,
      ),
    );
  }

  void sideChanged(OrderSide side) {
    if (state.isSubmitting || side == state.side) return;
    emit(_validated(state.copyWith(side: side, clearSubmitError: true)));
  }

  void quantityChanged(String text) {
    if (state.isSubmitting) return;
    emit(
      _validated(state.copyWith(quantityText: text, clearSubmitError: true)),
    );
  }

  /// Steps the quantity by [delta] (the +/- buttons), never below 1.
  void adjustQuantity(int delta) {
    if (state.isSubmitting) return;
    final current = state.validation.quantity ?? 0;
    final next = (current + delta).clamp(1, AppConfig.maxOrderQuantity);
    quantityChanged(next.toString());
  }

  /// Fills the largest quantity that is currently affordable / sellable.
  void fillMax() {
    final max = state.maxQuantity;
    if (max > 0) quantityChanged(max.toString());
  }

  Future<void> submit() async {
    if (!state.canSubmit) return;
    final quantity = state.validation.quantity!;
    emit(state.copyWith(status: StateStatus.loading, clearSubmitError: true));

    final result = await _placeOrder(
      symbol: state.symbol,
      side: state.side,
      quantity: quantity,
    );
    if (isClosed) return;

    if (result.isSuccess && result.data != null) {
      emit(
        state.copyWith(status: StateStatus.completed, placedOrder: result.data),
      );
    } else {
      emit(
        _validated(
          state.copyWith(
            status: StateStatus.errors,
            submitError: result.message,
          ),
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _marketSub.cancel();
    await _ledgerSub.cancel();
    return super.close();
  }
}
