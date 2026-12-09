import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/features/holdings/domain/entities/portfolio.dart';
import 'package:trading_app_flutter_assignment/features/holdings/domain/usecases/build_portfolio.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/cubit/holdings_state.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/quote.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/repository/market_repository.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/ledger.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/repository/trading_repository.dart';

/// Live portfolio: the account's holdings valued at the feed's prices.
///
/// It re-values on every price publication and every ledger change, always
/// from the repositories' *current* data (never from a cached copy), and emits
/// only when something actually changed. Rows then pick out their own symbol,
/// so a tick rebuilds the rows whose numbers moved, not the whole list.
class HoldingsCubit extends Cubit<HoldingsState> {
  HoldingsCubit({
    required TradingRepository trading,
    required MarketRepository market,
    BuildPortfolio buildPortfolio = const BuildPortfolio(),
  }) : _trading = trading,
       _market = market,
       _build = buildPortfolio,
       super(
         _compose(
           buildPortfolio,
           trading,
           market,
           HoldingSortField.pnl,
           BuildPortfolio.defaultAscending(HoldingSortField.pnl),
         ),
       ) {
    _marketSub = market.quotesStream.listen((_) => _refresh());
    _ledgerSub = trading.ledgerStream.listen((_) => _refresh());
  }

  final TradingRepository _trading;
  final MarketRepository _market;
  final BuildPortfolio _build;
  late final StreamSubscription<Map<String, Quote>> _marketSub;
  late final StreamSubscription<Ledger> _ledgerSub;

  static HoldingsState _compose(
    BuildPortfolio build,
    TradingRepository trading,
    MarketRepository market,
    HoldingSortField field,
    bool ascending,
  ) {
    final Portfolio portfolio = build(
      holdings: trading.ledger.holdings,
      quotes: market.snapshot,
      sortField: field,
      ascending: ascending,
    );
    return HoldingsState(
      positions: portfolio.positions,
      summary: portfolio.summary,
      sortField: field,
      ascending: ascending,
    );
  }

  void _refresh() {
    if (isClosed) return;
    emit(_compose(_build, _trading, _market, state.sortField, state.ascending));
  }

  /// Sorts by [field]. Choosing the active field again flips its direction;
  /// choosing a different one starts from that field's natural direction.
  void sortBy(HoldingSortField field) {
    final ascending = field == state.sortField
        ? !state.ascending
        : BuildPortfolio.defaultAscending(field);
    emit(_compose(_build, _trading, _market, field, ascending));
  }

  @override
  Future<void> close() async {
    await _marketSub.cancel();
    await _ledgerSub.cancel();
    return super.close();
  }
}
