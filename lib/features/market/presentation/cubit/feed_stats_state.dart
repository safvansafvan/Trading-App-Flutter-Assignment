import 'package:equatable/equatable.dart';

class FeedStatsState extends Equatable {
  const FeedStatsState({
    required this.ticksPerSecond,
    required this.uiUpdatesPerSecond,
  });

  static const FeedStatsState zero = FeedStatsState(
    ticksPerSecond: 0,
    uiUpdatesPerSecond: 0,
  );

  /// Raw ticks the engine generated during the last second.
  final int ticksPerSecond;

  /// Coalesced snapshots delivered to the UI during the last second.
  final int uiUpdatesPerSecond;

  @override
  List<Object?> get props => [ticksPerSecond, uiUpdatesPerSecond];
}
