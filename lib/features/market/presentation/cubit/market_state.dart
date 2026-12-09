import 'package:equatable/equatable.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/quote.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/stock.dart';

class MarketState extends Equatable {
  const MarketState({
    required this.status,
    required this.stocks,
    required this.quotes,
  });

  factory MarketState.initial() =>
      const MarketState(status: StateStatus.initial, stocks: [], quotes: {});

  final StateStatus status;

  /// The tradable universe (static).
  final List<Stock> stocks;

  /// Latest published quote per symbol (live).
  final Map<String, Quote> quotes;

  Quote? quoteOf(String symbol) => quotes[symbol];

  Stock? stockOf(String symbol) {
    for (final stock in stocks) {
      if (stock.symbol == symbol) return stock;
    }
    return null;
  }

  MarketState copyWith({
    StateStatus? status,
    List<Stock>? stocks,
    Map<String, Quote>? quotes,
  }) {
    return MarketState(
      status: status ?? this.status,
      stocks: stocks ?? this.stocks,
      quotes: quotes ?? this.quotes,
    );
  }

  @override
  List<Object?> get props => [status, stocks, quotes];
}
