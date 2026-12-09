import 'dart:async';
import 'dart:developer';

import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/utils/model/response_model.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/trading/data/datasource/ledger_local_datasource.dart';
import 'package:trading_app_flutter_assignment/features/trading/data/models/ledger_model.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/ledger.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order_validation.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/repository/trading_repository.dart';

class TradingRepositoryImpl implements TradingRepository {
  TradingRepositoryImpl({
    required LedgerLocalDataSource datasource,
    DateTime Function()? clock,
  }) : _datasource = datasource,
       _clock = clock ?? DateTime.now;

  final LedgerLocalDataSource _datasource;
  final DateTime Function() _clock;

  Ledger _ledger = Ledger.initial();
  final StreamController<Ledger> _controller =
      StreamController<Ledger>.broadcast();

  /// Tail of the queue of pending writes. Every state change chains onto it,
  /// so two taps (or two quick calls) are executed strictly one after the
  /// other and the second one validates against the first one's result.
  Future<void> _tail = Future<void>.value();

  @override
  Ledger get ledger => _ledger;

  @override
  Stream<Ledger> get ledgerStream => _controller.stream;

  @override
  Future<ResponseModel<Ledger>> load() async {
    try {
      final stored = _datasource.read();
      _ledger = stored?.ledger ?? Ledger.initial();
    } catch (e, st) {
      // A corrupt save must not brick the app; start a fresh account.
      log('Failed to read ledger, starting fresh', error: e, stackTrace: st);
      _ledger = Ledger.initial();
    }
    return ResponseModel.success(data: _ledger);
  }

  @override
  Future<ResponseModel<Order>> placeOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
    required Money price,
  }) {
    return _serialized(() async {
      try {
        final fill = _ledger.execute(
          symbol: symbol,
          side: side,
          quantity: quantity,
          price: price,
          at: _clock(),
        );
        // Persist first, publish second: if the write fails the in-memory
        // account is untouched, so memory and disk can never disagree.
        final saved = await _datasource.write(
          LedgerModel.fromEntity(fill.ledger),
        );
        if (!saved) {
          return ResponseModel<Order>.error(
            message: 'Could not save the order. Nothing was changed.',
          );
        }
        _publish(fill.ledger);
        return ResponseModel.success(data: fill.order);
      } on OrderRejectedException catch (e) {
        return ResponseModel<Order>.error(message: e.message);
      } catch (e, st) {
        log('Order failed', error: e, stackTrace: st);
        return ResponseModel<Order>.error(
          message: 'Could not place the order. Nothing was changed.',
        );
      }
    });
  }

  @override
  Future<ResponseModel<void>> reset() {
    return _serialized(() async {
      try {
        final fresh = Ledger.initial();
        final saved = await _datasource.write(LedgerModel.fromEntity(fresh));
        if (!saved) {
          return ResponseModel<void>.error(
            message: 'Could not reset the account.',
          );
        }
        _publish(fresh);
        return ResponseModel<void>.success();
      } catch (e, st) {
        log('Reset failed', error: e, stackTrace: st);
        return ResponseModel<void>.error(
          message: 'Could not reset the account.',
        );
      }
    });
  }

  void _publish(Ledger next) {
    _ledger = next;
    if (!_controller.isClosed) _controller.add(next);
  }

  Future<T> _serialized<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    // Keep the queue alive even if an action throws.
    _tail = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}
