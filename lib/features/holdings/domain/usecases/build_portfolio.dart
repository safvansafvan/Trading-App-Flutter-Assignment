import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/holdings/domain/entities/holding_position.dart';
import 'package:trading_app_flutter_assignment/features/holdings/domain/entities/portfolio.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/quote.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/holding.dart';

/// Values holdings at the given quotes, sorts them and totals them.
///
/// It is a pure function of `(holdings, quotes, sort)`. Rows and totals come
/// from the same inputs in the same pass, so the summary equals the sum of the
/// rows at every instant, however fast prices move.
class BuildPortfolio {
  const BuildPortfolio();

  /// Sort direction a field starts with: P&L and value high-to-low, symbols
  /// A-to-Z.
  static bool defaultAscending(HoldingSortField field) =>
      field == HoldingSortField.symbol;

  Portfolio call({
    required List<Holding> holdings,
    required Map<String, Quote> quotes,
    HoldingSortField sortField = HoldingSortField.pnl,
    bool? ascending,
  }) {
    if (holdings.isEmpty) return Portfolio.empty;

    final positions = [
      for (final holding in holdings)
        HoldingPosition(
          symbol: holding.symbol,
          quantity: holding.quantity,
          invested: holding.invested,
          averageCost: holding.averageCost,
          // If a price were ever missing, value the position at cost rather
          // than showing a bogus gain or loss.
          ltp: quotes[holding.symbol]?.ltp ?? holding.averageCost,
        ),
    ]..sort(_comparator(sortField, ascending ?? defaultAscending(sortField)));

    var invested = Money.zero;
    var currentValue = Money.zero;
    for (final position in positions) {
      invested += position.invested;
      currentValue += position.currentValue;
    }

    return Portfolio(
      positions: positions,
      summary: PortfolioSummary(invested: invested, currentValue: currentValue),
    );
  }

  static Comparator<HoldingPosition> _comparator(
    HoldingSortField field,
    bool ascending,
  ) {
    return (a, b) {
      final primary = switch (field) {
        HoldingSortField.pnl => a.pnl.compareTo(b.pnl),
        HoldingSortField.symbol => a.symbol.compareTo(b.symbol),
        HoldingSortField.currentValue => a.currentValue.compareTo(
          b.currentValue,
        ),
      };
      if (primary != 0) return ascending ? primary : -primary;
      // Stable, deterministic tie-break so equal rows never swap places.
      return a.symbol.compareTo(b.symbol);
    };
  }
}
