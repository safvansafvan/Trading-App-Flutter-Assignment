import 'package:equatable/equatable.dart';

/// Running counters of the mock feed. Rates are derived by diffing two
/// snapshots taken a second apart.
class FeedMetrics extends Equatable {
  const FeedMetrics({required this.ticksGenerated, required this.publishes});

  static const FeedMetrics zero = FeedMetrics(ticksGenerated: 0, publishes: 0);

  /// Raw price ticks applied to the live book.
  final int ticksGenerated;

  /// Coalesced snapshots handed to the UI.
  final int publishes;

  @override
  List<Object?> get props => [ticksGenerated, publishes];
}
