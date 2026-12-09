import 'package:equatable/equatable.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/holdings/domain/entities/holding_position.dart';

/// Totals across every position.
class PortfolioSummary extends Equatable {
  const PortfolioSummary({required this.invested, required this.currentValue});

  static const PortfolioSummary empty = PortfolioSummary(
    invested: Money.zero,
    currentValue: Money.zero,
  );

  final Money invested;
  final Money currentValue;

  Money get pnl => currentValue - invested;

  int get pnlBps => pnl.basisPointsOf(invested);

  @override
  List<Object?> get props => [invested, currentValue];
}

/// Sorted positions together with the totals computed from those very rows.
class Portfolio extends Equatable {
  const Portfolio({required this.positions, required this.summary});

  static const Portfolio empty = Portfolio(
    positions: [],
    summary: PortfolioSummary.empty,
  );

  final List<HoldingPosition> positions;
  final PortfolioSummary summary;

  @override
  List<Object?> get props => [positions, summary];
}
