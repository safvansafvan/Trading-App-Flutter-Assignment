import 'package:trading_app_flutter_assignment/core/utils/money.dart';

/// Tunable constants for the whole app. Everything that a reviewer might want
/// to tweak (feed speed, wallet size, limits) lives here instead of being
/// scattered across the code base.
class AppConfig {
  AppConfig._();

  static const String appName = 'Trading App';

  // ── Wallet ────────────────────────────────────────────────────────────────
  /// Balance every fresh install (and "Reset account") starts with: ₹10,00,000.
  static const Money startingBalance = Money(100000000);

  // ── Mock market feed ──────────────────────────────────────────────────────
  /// Smallest price increment, as on NSE equities: ₹0.05.
  static const Money tickSize = Money(5);

  /// Default tick rate, in ticks per second **per stock**.
  static const int defaultTicksPerSecondPerStock = 5;

  /// Rates offered in the feed settings sheet. `20` and `50` are stress levels
  /// (200 / 500 ticks per second across the 10 stocks).
  static const List<int> tickRateOptions = [1, 2, 5, 10, 20, 50];

  /// How often the engine wakes up to generate ticks.
  static const Duration engineStep = Duration(milliseconds: 20);

  /// Minimum gap between two UI publications. Ticks are applied to the live
  /// book immediately but the UI only sees the coalesced result at this
  /// cadence, so rebuild cost is bounded no matter how fast the feed runs.
  static const Duration uiFlushInterval = Duration(milliseconds: 100);

  /// Prices are clamped to ±10 % of the previous close (exchange circuit band).
  static const int circuitLimitBps = 1000;

  /// Standard deviation of a single tick, in basis points of price.
  static const int tickVolatilityBps = 2;

  /// Strength of the pull back towards the previous close (per tick, in
  /// per-mille of the current gap). Keeps long sessions inside a realistic
  /// intraday range instead of random-walking away.
  static const int meanReversionPerMille = 1;

  /// Background flash length for a price change.
  static const Duration flashDuration = Duration(milliseconds: 450);

  // ── Orders ────────────────────────────────────────────────────────────────
  static const int maxOrderQuantity = 100000;

  /// Order history kept on the device (oldest are dropped beyond this).
  static const int maxStoredOrders = 500;

  // ── Watchlists ────────────────────────────────────────────────────────────
  static const int maxWatchlists = 10;
  static const int maxWatchlistNameLength = 24;
  static const String defaultWatchlistName = 'My Watchlist';
  static const List<String> defaultWatchlistSymbols = [
    'RELIANCE',
    'TCS',
    'INFY',
    'HDFCBANK',
    'SBIN',
  ];
}
