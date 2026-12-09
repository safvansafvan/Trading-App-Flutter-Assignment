import 'package:trading_app_flutter_assignment/features/market/domain/entities/feed_metrics.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/quote.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/stock.dart';

/// The **single source of price data** for the whole app. Screens, the ticket
/// and the portfolio all read prices through this contract.
abstract class MarketRepository {
  /// The tradable universe (the 10 stocks), in display order.
  List<Stock> get stocks;

  /// Latest published quotes for every stock.
  Map<String, Quote> get snapshot;

  /// Absolute latest price for [symbol], **not** throttled by the UI cadence.
  /// Order execution uses this so a fill always happens at the LTP of the
  /// moment of submission.
  Quote? quoteOf(String symbol);

  /// Coalesced snapshots, emitted at a bounded rate and only when something
  /// changed. This is what the UI listens to.
  Stream<Map<String, Quote>> get quotesStream;

  int get ticksPerSecondPerStock;
  bool get isRunning;
  FeedMetrics get metrics;

  void start();
  void pause();

  /// Restarts the feed and immediately republishes the latest prices.
  void resume();

  /// Changes the tick rate (ticks per second per stock). A debug setting: it
  /// is intentionally not persisted, so the app always boots at the default.
  void setTickRate(int ticksPerSecondPerStock);
}
