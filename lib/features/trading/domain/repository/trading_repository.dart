import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/utils/model/response_model.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/ledger.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order.dart';

/// Owner of the account: wallet, holdings and order history.
abstract class TradingRepository {
  /// The current account. Always available (an empty account before [load]).
  Ledger get ledger;

  /// Emits the new ledger after every successful change.
  Stream<Ledger> get ledgerStream;

  /// Reads the persisted account; call once at start-up.
  Future<ResponseModel<Ledger>> load();

  /// Executes a market order at [price].
  ///
  /// Validation, the balance / holding update and persistence happen as one
  /// atomic step, and concurrent calls are serialised: either the order is
  /// fully applied and saved, or nothing changes.
  Future<ResponseModel<Order>> placeOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
    required Money price,
  });

  /// Wipes holdings and history and restores the starting balance.
  Future<ResponseModel<void>> reset();
}
