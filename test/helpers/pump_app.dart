import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app_flutter_assignment/core/routes/routes.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_theme.dart';
import 'package:trading_app_flutter_assignment/features/market/data/datasource/mock_market_datasource.dart';
import 'package:trading_app_flutter_assignment/features/market/data/repository/market_repository_impl.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/feed_settings_cubit.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/market_cubit.dart';

/// A deterministic market for widget tests. The feed is never started (no
/// timers); tests advance it by hand with [advance].
class TestMarket {
  TestMarket({int seed = 1, int rate = 20})
    : datasource = MockMarketDataSource(
        random: Random(seed),
        ticksPerSecondPerStock: rate,
      ) {
    repository = MarketRepositoryImpl(datasource: datasource);
  }

  final MockMarketDataSource datasource;
  late final MarketRepositoryImpl repository;

  /// Runs the engine for [duration] and publishes to the UI.
  void advance([Duration duration = const Duration(milliseconds: 500)]) {
    var left = duration;
    const step = Duration(milliseconds: 20);
    while (left > Duration.zero) {
      datasource.advance(step);
      left -= step;
    }
    datasource.publish();
  }

  /// [advance] followed by enough pumps for the update to reach the widgets
  /// (stream delivery is asynchronous, so one pump is not enough).
  Future<void> tick(
    WidgetTester tester, [
    Duration duration = const Duration(milliseconds: 500),
  ]) async {
    advance(duration);
    await tester.pump();
    await tester.pump();
  }
}

/// Mounts [child] with the app theme, ScreenUtil and the given providers.
Future<void> pumpApp(
  WidgetTester tester, {
  required Widget child,
  required TestMarket market,
  List<BlocProvider> providers = const [],
}) async {
  tester.view.physicalSize = const Size(1080, 2200);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<MarketCubit>(
          create: (_) => MarketCubit(repository: market.repository),
        ),
        BlocProvider<FeedSettingsCubit>(
          create: (_) => FeedSettingsCubit(repository: market.repository),
        ),
        ...providers,
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        builder: (_, _) => MaterialApp(
          navigatorKey: AppNavigation.navigationKey,
          scaffoldMessengerKey: AppNavigation.messengerKey,
          theme: AppTheme.light(),
          home: child,
        ),
      ),
    ),
  );
  await tester.pump();
}
