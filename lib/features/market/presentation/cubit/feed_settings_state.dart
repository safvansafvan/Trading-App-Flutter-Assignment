import 'package:equatable/equatable.dart';

class FeedSettingsState extends Equatable {
  const FeedSettingsState({
    required this.ticksPerSecondPerStock,
    required this.isRunning,
  });

  /// Ticks per second **per stock**; the feed total is this × 10 stocks.
  final int ticksPerSecondPerStock;
  final bool isRunning;

  FeedSettingsState copyWith({int? ticksPerSecondPerStock, bool? isRunning}) {
    return FeedSettingsState(
      ticksPerSecondPerStock:
          ticksPerSecondPerStock ?? this.ticksPerSecondPerStock,
      isRunning: isRunning ?? this.isRunning,
    );
  }

  @override
  List<Object?> get props => [ticksPerSecondPerStock, isRunning];
}
