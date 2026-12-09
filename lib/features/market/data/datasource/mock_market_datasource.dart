import 'dart:async';
import 'dart:math';

import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/constants/app_data.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/feed_metrics.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/quote.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/stock.dart';

/// Simulated exchange feed.
///
/// ## Two clocks
/// 1. **Tick clock** – every [engineStep] the engine works out how many ticks
///    are due (`rate × stocks × elapsed`) and applies them to the *live book*.
///    The live book is always up to date; order execution reads from it.
/// 2. **Publish clock** – every [uiFlushInterval] the engine publishes one
///    coalesced snapshot containing only the stocks whose price actually
///    moved. The UI therefore sees at most `1 / uiFlushInterval` updates per
///    stock per second, however fast the feed is. A 500 ticks/s stress run
///    costs the same number of rebuilds as a 50 ticks/s one.
///
/// ## Price model
/// Prices live on the NSE tick grid (₹0.05) as integer paise. Each tick is a
/// Gaussian step scaled to the price, a small pull back to the previous close
/// and a clamp to the ±10 % circuit band. Doubles are only used to *draw* the
/// random step; the resulting price is always snapped to an integer.
class MockMarketDataSource {
  MockMarketDataSource({
    List<StockSeed> seeds = AppData.stockSeeds,
    Random? random,
    int ticksPerSecondPerStock = AppConfig.defaultTicksPerSecondPerStock,
    this.engineStep = AppConfig.engineStep,
    this.uiFlushInterval = AppConfig.uiFlushInterval,
    this.maxCatchUp = const Duration(milliseconds: 250),
  }) : _random = random ?? Random(),
       _ticksPerSecondPerStock = ticksPerSecondPerStock {
    final tick = AppConfig.tickSize.paise;
    for (final seed in seeds) {
      final instrument = _Instrument(
        symbol: seed.symbol,
        previousClose: seed.pricePaise,
        circuitBps: AppConfig.circuitLimitBps,
        tick: tick,
      );
      _instruments.add(instrument);
      _bySymbol[seed.symbol] = instrument;
      _stocks.add(
        Stock(
          symbol: seed.symbol,
          name: seed.name,
          previousClose: Money(seed.pricePaise),
        ),
      );
      _published[seed.symbol] = instrument.toQuote();
    }
  }

  final Random _random;
  final Duration engineStep;
  final Duration uiFlushInterval;

  /// Upper bound on the time one engine step may account for. After a stall
  /// (debugger pause, jank) the engine does not unleash a burst of ticks.
  final Duration maxCatchUp;

  final List<Stock> _stocks = [];
  final List<_Instrument> _instruments = [];
  final Map<String, _Instrument> _bySymbol = {};
  final Map<String, Quote> _published = {};
  final StreamController<Map<String, Quote>> _controller =
      StreamController<Map<String, Quote>>.broadcast();

  final Stopwatch _clock = Stopwatch();
  Timer? _timer;
  Duration _lastElapsed = Duration.zero;
  Duration _sinceFlush = Duration.zero;

  int _ticksPerSecondPerStock;

  /// Fractional ticks carried between steps, in micro-ticks, so the long-run
  /// rate is exact even when a step is not a whole number of ticks.
  int _tickBudgetMicro = 0;

  int _ticksGenerated = 0;
  int _publishes = 0;

  List<Stock> get stocks => List.unmodifiable(_stocks);

  Map<String, Quote> get snapshot => Map.unmodifiable(_published);

  Stream<Map<String, Quote>> get quotesStream => _controller.stream;

  int get ticksPerSecondPerStock => _ticksPerSecondPerStock;

  bool get isRunning => _timer != null;

  FeedMetrics get metrics =>
      FeedMetrics(ticksGenerated: _ticksGenerated, publishes: _publishes);

  /// Latest live price, bypassing the UI publish cadence.
  Quote? quoteOf(String symbol) => _bySymbol[symbol]?.toQuote();

  void setTickRate(int ticksPerSecondPerStock) {
    _ticksPerSecondPerStock = max(0, ticksPerSecondPerStock);
  }

  void start() {
    if (_timer != null) return;
    _clock
      ..reset()
      ..start();
    _lastElapsed = Duration.zero;
    _timer = Timer.periodic(engineStep, (_) => _onTimer());
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
    _clock.stop();
  }

  void resume() {
    start();
    publish();
  }

  /// Advances the simulation by [elapsed]. Driven by the periodic timer; it is
  /// public so tests can run the engine deterministically without real time.
  void advance(Duration elapsed) {
    if (_ticksPerSecondPerStock > 0 && _instruments.isNotEmpty) {
      _tickBudgetMicro +=
          _ticksPerSecondPerStock *
          _instruments.length *
          elapsed.inMicroseconds;
      final due = _tickBudgetMicro ~/ 1000000;
      _tickBudgetMicro -= due * 1000000;
      for (var i = 0; i < due; i++) {
        _applyTick(_instruments[_random.nextInt(_instruments.length)]);
      }
      _ticksGenerated += due;
    }

    _sinceFlush += elapsed;
    if (_sinceFlush >= uiFlushInterval) {
      _sinceFlush = Duration.zero;
      publish();
    }
  }

  /// Publishes one snapshot containing every stock that moved since the last
  /// publication. No-op when nothing changed.
  void publish() {
    var changed = false;
    for (final instrument in _instruments) {
      if (instrument.ltp == instrument.publishedLtp) continue;
      instrument.publishedLtp = instrument.ltp;
      _published[instrument.symbol] = instrument.toQuote();
      changed = true;
    }
    if (!changed || _controller.isClosed) return;
    _publishes++;
    _controller.add(Map.unmodifiable(_published));
  }

  void dispose() {
    pause();
    _controller.close();
  }

  void _onTimer() {
    final now = _clock.elapsed;
    var delta = now - _lastElapsed;
    _lastElapsed = now;
    if (delta > maxCatchUp) delta = maxCatchUp;
    advance(delta);
  }

  void _applyTick(_Instrument instrument) {
    final tick = instrument.tick;
    final gap = instrument.ltp - instrument.previousClose;

    final noise =
        _gaussian() * instrument.ltp * AppConfig.tickVolatilityBps / 10000;
    final pull = -gap * AppConfig.meanReversionPerMille / 1000;
    final raw = noise + pull;

    var step = (raw / tick).round() * tick;
    if (step == 0) step = raw >= 0 ? tick : -tick; // every tick moves the price

    instrument.ltp = (instrument.ltp + step).clamp(
      instrument.lowerBound,
      instrument.upperBound,
    );
  }

  /// Standard normal sample (Box–Muller).
  double _gaussian() {
    final u1 = 1 - _random.nextDouble(); // (0, 1]
    final u2 = _random.nextDouble();
    return sqrt(-2 * log(u1)) * cos(2 * pi * u2);
  }
}

class _Instrument {
  _Instrument({
    required this.symbol,
    required this.previousClose,
    required int circuitBps,
    required this.tick,
  }) : ltp = previousClose,
       publishedLtp = previousClose {
    final lower = previousClose * (10000 - circuitBps) ~/ 10000;
    final upper = previousClose * (10000 + circuitBps) ~/ 10000;
    lowerBound = max(tick, (lower ~/ tick) * tick);
    upperBound = (upper ~/ tick) * tick;
  }

  final String symbol;
  final int previousClose;
  final int tick;

  late final int lowerBound;
  late final int upperBound;

  /// Live price, updated on every tick.
  int ltp;

  /// Price most recently handed to the UI.
  int publishedLtp;

  Quote toQuote() => Quote(
    symbol: symbol,
    ltp: Money(ltp),
    previousClose: Money(previousClose),
  );
}
