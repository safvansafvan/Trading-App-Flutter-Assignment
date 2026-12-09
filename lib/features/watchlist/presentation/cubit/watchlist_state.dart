import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/utils/model/ui_message.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/entities/watchlist.dart';

class WatchlistState extends Equatable {
  const WatchlistState({
    required this.status,
    required this.watchlists,
    this.selectedId,
    this.message,
  });

  factory WatchlistState.initial() =>
      const WatchlistState(status: StateStatus.initial, watchlists: []);

  final StateStatus status;
  final List<Watchlist> watchlists;
  final String? selectedId;

  /// One-shot feedback for the UI (validation / persistence errors).
  final UiMessage? message;

  /// The watchlist being shown. Falls back to the first one if the selected id
  /// no longer exists (e.g. it was just deleted).
  Watchlist? get selected =>
      watchlists.firstWhereOrNull((w) => w.id == selectedId) ??
      watchlists.firstOrNull;

  WatchlistState copyWith({
    StateStatus? status,
    List<Watchlist>? watchlists,
    String? selectedId,
    UiMessage? message,
  }) {
    return WatchlistState(
      status: status ?? this.status,
      watchlists: watchlists ?? this.watchlists,
      selectedId: selectedId ?? this.selectedId,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, watchlists, selectedId, message];
}
