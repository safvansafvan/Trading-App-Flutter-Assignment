import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/features/market/data/datasource/mock_market_datasource.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/feed_metrics.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/quote.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/stock.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/repository/market_repository.dart';

class MarketRepositoryImpl implements MarketRepository {
  MarketRepositoryImpl({required MockMarketDataSource datasource})
    : _datasource = datasource;

  final MockMarketDataSource _datasource;

  @override
  List<Stock> get stocks => _datasource.stocks;

  @override
  Map<String, Quote> get snapshot => _datasource.snapshot;

  @override
  Quote? quoteOf(String symbol) => _datasource.quoteOf(symbol);

  @override
  Stream<Map<String, Quote>> get quotesStream => _datasource.quotesStream;

  @override
  int get ticksPerSecondPerStock => _datasource.ticksPerSecondPerStock;

  @override
  bool get isRunning => _datasource.isRunning;

  @override
  FeedMetrics get metrics => _datasource.metrics;

  @override
  void start() => _datasource.start();

  @override
  void pause() => _datasource.pause();

  @override
  void resume() => _datasource.resume();

  @override
  void setTickRate(int ticksPerSecondPerStock) {
    const allowed = AppConfig.tickRateOptions;
    final rate = ticksPerSecondPerStock.clamp(allowed.first, allowed.last);
    _datasource.setTickRate(rate);
  }
}
