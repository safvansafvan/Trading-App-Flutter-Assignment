import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app_flutter_assignment/features/market/data/datasource/mock_market_datasource.dart';
import 'package:trading_app_flutter_assignment/features/market/data/repository/market_repository_impl.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/feed_settings_cubit.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/market_cubit.dart';

void main() {
  late MockMarketDataSource datasource;
  late MarketRepositoryImpl repository;

  setUp(() {
    datasource = MockMarketDataSource(
      random: Random(7),
      ticksPerSecondPerStock: 20,
    );
    repository = MarketRepositoryImpl(datasource: datasource);
  });

  tearDown(() => datasource.dispose());

  test('starts with a full snapshot of all 10 stocks', () async {
    final cubit = MarketCubit(repository: repository);
    addTearDown(cubit.close);
    expect(cubit.state.stocks, hasLength(10));
    expect(cubit.state.quotes, hasLength(10));
    expect(cubit.state.quoteOf('RELIANCE'), isNotNull);
  });

  test(
    're-created cubit starts from the latest prices (no stale data)',
    () async {
      final first = MarketCubit(repository: repository);
      final initial = first.state.quotes['TCS'];
      for (var i = 0; i < 20; i++) {
        datasource.advance(const Duration(milliseconds: 100));
      }
      await first.close();

      // e.g. the user navigated away and came back to a fresh screen
      final second = MarketCubit(repository: repository);
      addTearDown(second.close);
      expect(second.state.quotes['TCS'], isNot(initial));
      expect(second.state.quotes['TCS'], datasource.snapshot['TCS']);
    },
  );

  test('emits a new state when the feed publishes', () async {
    final cubit = MarketCubit(repository: repository);
    addTearDown(cubit.close);
    final before = cubit.state.quotes;

    final emitted = <Object>[];
    final sub = cubit.stream.listen(emitted.add);
    datasource.advance(const Duration(milliseconds: 100));
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(emitted, isNotEmpty);
    expect(cubit.state.quotes, isNot(before));
    expect(cubit.state.quotes, datasource.snapshot);
  });

  test(
    'app lifecycle: pause on hide, resume only if feed was running',
    () async {
      final market = MarketCubit(repository: repository);
      final settings = FeedSettingsCubit(repository: repository);
      addTearDown(market.close);
      addTearDown(settings.close);

      repository.start();
      expect(repository.isRunning, isTrue);

      market.pauseFeed();
      expect(repository.isRunning, isFalse);
      market.resumeFeed();
      expect(repository.isRunning, isTrue);

      // user pauses manually, then the app is hidden and shown again
      settings.toggleRunning();
      expect(repository.isRunning, isFalse);
      market.pauseFeed();
      market.resumeFeed();
      expect(repository.isRunning, isFalse, reason: 'manual pause must stick');
    },
  );

  test('tick rate is clamped to the supported range', () {
    final settings = FeedSettingsCubit(repository: repository);
    addTearDown(settings.close);
    settings.setTickRate(500);
    expect(settings.state.ticksPerSecondPerStock, 50);
    settings.setTickRate(0);
    expect(settings.state.ticksPerSecondPerStock, 1);
    settings.setTickRate(10);
    expect(settings.state.ticksPerSecondPerStock, 10);
  });
}
