import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/feed_metrics.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/repository/market_repository.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/feed_stats_state.dart';

/// Measures what the feed is really doing, once per second. Scoped to the
/// settings sheet, so it only polls while that sheet is visible.
class FeedStatsCubit extends Cubit<FeedStatsState> {
  FeedStatsCubit({required MarketRepository repository})
    : _repository = repository,
      _last = repository.metrics,
      super(FeedStatsState.zero) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _sample());
  }

  final MarketRepository _repository;
  late final Timer _timer;
  FeedMetrics _last;

  void _sample() {
    final now = _repository.metrics;
    emit(
      FeedStatsState(
        ticksPerSecond: now.ticksGenerated - _last.ticksGenerated,
        uiUpdatesPerSecond: now.publishes - _last.publishes,
      ),
    );
    _last = now;
  }

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}
