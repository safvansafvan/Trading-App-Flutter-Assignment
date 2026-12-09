import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/quote.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/repository/market_repository.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/market_state.dart';

/// App-wide view of live prices. Lives for the whole app session, so a screen
/// that is opened (or re-opened) always starts from the latest published
/// prices instead of whatever it last saw.
///
/// Rows never watch this cubit as a whole: they `BlocSelector` their own
/// symbol's [Quote], so a tick for RELIANCE rebuilds the RELIANCE row only.
class MarketCubit extends Cubit<MarketState> {
  MarketCubit({required MarketRepository repository})
    : _repository = repository,
      super(
        MarketState(
          status: StateStatus.completed,
          stocks: repository.stocks,
          quotes: repository.snapshot,
        ),
      ) {
    _subscription = repository.quotesStream.listen(_onQuotes);
  }

  final MarketRepository _repository;
  late final StreamSubscription<Map<String, Quote>> _subscription;

  /// True when *we* paused the feed because the app was hidden, so on return
  /// we only restart a feed the user had not paused manually.
  bool _pausedByLifecycle = false;

  void _onQuotes(Map<String, Quote> quotes) {
    if (isClosed) return;
    emit(state.copyWith(quotes: quotes));
  }

  /// Called when the app goes to the background.
  void pauseFeed() {
    _pausedByLifecycle = _repository.isRunning;
    _repository.pause();
  }

  /// Called when the app returns to the foreground. Re-syncs immediately so
  /// the user never sees prices from before they left.
  void resumeFeed() {
    if (_pausedByLifecycle) {
      _pausedByLifecycle = false;
      _repository.resume();
    }
    emit(state.copyWith(quotes: _repository.snapshot));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
