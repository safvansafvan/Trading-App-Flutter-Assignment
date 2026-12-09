import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/di/dependency_injection.dart';
import 'package:trading_app_flutter_assignment/core/routes/routes.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_theme.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/repository/market_repository.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/feed_settings_cubit.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/market_cubit.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/cubit/holdings_cubit.dart';
import 'package:trading_app_flutter_assignment/features/home/presentation/cubit/home_cubit.dart';
import 'package:trading_app_flutter_assignment/features/home/presentation/screens/home_screen.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:trading_app_flutter_assignment/features/widgets/app_lifecycle_gate.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        log(
          'Unhandled Flutter error',
          error: details.exception,
          stackTrace: details.stack,
        );
      };
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
      await setup();
      // The feed is the single source of prices; it runs for the whole session.
      getIt<MarketRepository>().start();
      runApp(const MyApp());
    },
    (error, stackTrace) =>
        log('Uncaught zone error', error: error, stackTrace: stackTrace),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => MarketCubit(repository: getIt())),
        BlocProvider(create: (_) => FeedSettingsCubit(repository: getIt())),
        BlocProvider(create: (_) => HomeCubit()),
        BlocProvider(
          create: (_) => HoldingsCubit(trading: getIt(), market: getIt()),
        ),
        BlocProvider(
          create: (_) => WatchlistCubit(repository: getIt())..load(),
        ),
      ],
      child: Builder(
        builder: (context) => AppLifecycleGate(
          onPause: () {
            context.read<MarketCubit>().pauseFeed();
            context.read<FeedSettingsCubit>().sync();
          },
          onResume: () {
            context.read<MarketCubit>().resumeFeed();
            context.read<FeedSettingsCubit>().sync();
          },
          child: ScreenUtilInit(
            designSize: const Size(375, 812),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (context, child) => MaterialApp(
              title: AppConfig.appName,
              debugShowCheckedModeBanner: false,
              navigatorKey: AppNavigation.navigationKey,
              scaffoldMessengerKey: AppNavigation.messengerKey,
              theme: AppTheme.light(),
              home: const HomeScreen(),
            ),
          ),
        ),
      ),
    );
  }
}
