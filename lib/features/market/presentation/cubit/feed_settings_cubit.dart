import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/repository/market_repository.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/feed_settings_state.dart';

/// Debug controls for the mock feed: tick rate and pause/resume.
class FeedSettingsCubit extends Cubit<FeedSettingsState> {
  FeedSettingsCubit({required MarketRepository repository})
    : _repository = repository,
      super(
        FeedSettingsState(
          ticksPerSecondPerStock: repository.ticksPerSecondPerStock,
          isRunning: repository.isRunning,
        ),
      );

  final MarketRepository _repository;

  void setTickRate(int ticksPerSecondPerStock) {
    _repository.setTickRate(ticksPerSecondPerStock);
    emit(
      state.copyWith(
        ticksPerSecondPerStock: _repository.ticksPerSecondPerStock,
      ),
    );
  }

  void toggleRunning() {
    if (_repository.isRunning) {
      _repository.pause();
    } else {
      _repository.resume();
    }
    emit(state.copyWith(isRunning: _repository.isRunning));
  }

  /// Re-reads the feed's state, e.g. after the app was backgrounded and the
  /// feed was paused/resumed behind this cubit's back.
  void sync() {
    emit(
      FeedSettingsState(
        ticksPerSecondPerStock: _repository.ticksPerSecondPerStock,
        isRunning: _repository.isRunning,
      ),
    );
  }
}
