import 'package:equatable/equatable.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/features/holdings/domain/entities/holding_position.dart';
import 'package:trading_app_flutter_assignment/features/holdings/domain/entities/portfolio.dart';

class HoldingsState extends Equatable {
  const HoldingsState({
    required this.positions,
    required this.summary,
    required this.sortField,
    required this.ascending,
  });

  final List<HoldingPosition> positions;
  final PortfolioSummary summary;
  final HoldingSortField sortField;
  final bool ascending;

  bool get isEmpty => positions.isEmpty;

  /// Symbols in display order. The list view rebuilds only when this changes
  /// (a holding added / removed / re-ranked), not when a price ticks.
  List<String> get symbols => [for (final p in positions) p.symbol];

  HoldingPosition? positionOf(String symbol) {
    for (final position in positions) {
      if (position.symbol == symbol) return position;
    }
    return null;
  }

  @override
  List<Object?> get props => [positions, summary, sortField, ascending];
}
