import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/constants/app_data.dart';
import 'package:trading_app_flutter_assignment/features/market/data/datasource/mock_market_datasource.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/quote.dart';

const _step = Duration(milliseconds: 20);

/// Runs [engine] for [seconds] of simulated time in 20 ms steps.
void _run(MockMarketDataSource engine, int seconds) {
  for (var i = 0; i < seconds * 50; i++) {
    engine.advance(_step);
  }
}

void main() {
  late MockMarketDataSource engine;

  MockMarketDataSource build({int rate = 5}) =>
      MockMarketDataSource(random: Random(42), ticksPerSecondPerStock: rate);

  group('tick generation', () {
    test('emits exactly rate x stocks ticks per second', () {
      engine = build(rate: 5);
      _run(engine, 1);
      expect(engine.metrics.ticksGenerated, 50); // 5/s x 10 stocks
    });

    test('rate is exact over long runs, even at awkward rates', () {
      engine = build(rate: 7);
      _run(engine, 10);
      expect(engine.metrics.ticksGenerated, 700);
    });

    test('changing the tick rate takes effect immediately', () {
      engine = build(rate: 1);
      _run(engine, 1);
      expect(engine.metrics.ticksGenerated, 10);
      engine.setTickRate(10);
      _run(engine, 1);
      expect(engine.metrics.ticksGenerated, 10 + 100);
    });

    test('a long stall is capped instead of producing a tick burst', () {
      engine = build(rate: 5);
      engine.start();
      addTearDown(engine.dispose);
      // Simulates what the timer callback does after a 10 s stall.
      engine.advance(engine.maxCatchUp);
      expect(
        engine.metrics.ticksGenerated,
        lessThanOrEqualTo(5 * 10 * 0.25 + 1),
      );
    });
  });

  group('UI publication is coalesced (stress behaviour)', () {
    test(
      '500 ticks/s produces at most 10 UI publications per second',
      () async {
        engine = build(rate: 50);
        var emissions = 0;
        final sub = engine.quotesStream.listen((_) => emissions++);

        _run(engine, 1);
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(engine.metrics.ticksGenerated, 500);
        expect(engine.metrics.publishes, lessThanOrEqualTo(10));
        expect(emissions, lessThanOrEqualTo(10));
        expect(emissions, greaterThan(0));
      },
    );

    test('publication count does not grow with tick rate', () {
      final slow = build(rate: 5);
      final stress = build(rate: 50);
      _run(slow, 5);
      _run(stress, 5);
      // 10x more ticks, essentially the same UI work.
      expect(stress.metrics.ticksGenerated, 10 * slow.metrics.ticksGenerated);
      expect(
        (stress.metrics.publishes - slow.metrics.publishes).abs(),
        lessThanOrEqualTo(5),
      );
    });

    test('live price is ahead of the published snapshot between flushes', () {
      engine = build(rate: 50);
      // 40 ms of ticks: less than one 100 ms publish interval.
      engine.advance(_step);
      engine.advance(_step);
      final published = engine.snapshot;
      final live = {
        for (final stock in engine.stocks)
          stock.symbol: engine.quoteOf(stock.symbol)!,
      };
      expect(
        live.values.any((quote) => quote != published[quote.symbol]),
        isTrue,
        reason: 'order execution must see the real LTP, not the throttled one',
      );
    });

    test('publish emits nothing when no price moved', () async {
      engine = build(rate: 5);
      var emissions = 0;
      final sub = engine.quotesStream.listen((_) => emissions++);
      engine.publish();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(emissions, 0);
    });
  });

  group('price model', () {
    test(
      'every price stays on the 5-paise tick grid and inside the circuit band',
      () {
        engine = build(rate: 50);
        _run(engine, 120); // 60,000 ticks
        for (final seed in AppData.stockSeeds) {
          final quote = engine.quoteOf(seed.symbol)!;
          expect(
            quote.ltp.paise % AppConfig.tickSize.paise,
            0,
            reason: seed.symbol,
          );
          final maxMove = seed.pricePaise * AppConfig.circuitLimitBps ~/ 10000;
          expect(
            (quote.ltp.paise - seed.pricePaise).abs(),
            lessThanOrEqualTo(maxMove),
          );
          expect(quote.ltp.paise, greaterThan(0));
        }
      },
    );

    test('prices actually move in both directions', () {
      engine = build(rate: 20);
      final trends = <PriceTrend>{};
      for (var i = 0; i < 200; i++) {
        engine.advance(const Duration(milliseconds: 100));
        for (final stock in engine.stocks) {
          trends.add(engine.quoteOf(stock.symbol)!.trend);
        }
      }
      expect(trends, containsAll([PriceTrend.up, PriceTrend.down]));
    });

    test('same seed gives the same prices (deterministic for tests)', () {
      final a = build(rate: 10);
      final b = build(rate: 10);
      _run(a, 5);
      _run(b, 5);
      for (final stock in a.stocks) {
        expect(a.quoteOf(stock.symbol), b.quoteOf(stock.symbol));
      }
    });

    test('change and change % are measured against the previous close', () {
      engine = build(rate: 50);
      _run(engine, 5);
      for (final stock in engine.stocks) {
        final quote = engine.quoteOf(stock.symbol)!;
        expect(quote.previousClose, stock.previousClose);
        expect(quote.change, quote.ltp - stock.previousClose);
      }
    });
  });

  group('lifecycle', () {
    test('pause stops the timer, resume restarts it and republishes', () async {
      engine = build(rate: 50);
      addTearDown(engine.dispose);
      engine.start();
      expect(engine.isRunning, isTrue);
      engine.pause();
      expect(engine.isRunning, isFalse);

      engine.advance(_step);
      engine.advance(_step); // moves live prices, no publish yet
      var emissions = 0;
      final sub = engine.quotesStream.listen((_) => emissions++);
      engine.resume();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(engine.isRunning, isTrue);
      expect(emissions, 1, reason: 'resume must push fresh prices to the UI');
      for (final stock in engine.stocks) {
        expect(engine.snapshot[stock.symbol], engine.quoteOf(stock.symbol));
      }
    });
  });
}
