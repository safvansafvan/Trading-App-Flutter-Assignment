import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/di/dependency_injection.dart';
import 'package:trading_app_flutter_assignment/core/routes/routes.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_theme.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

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
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        navigatorKey: AppNavigation.navigationKey,
        scaffoldMessengerKey: AppNavigation.messengerKey,
        theme: AppTheme.light(),
        home: const Scaffold(
          body: Center(child: KLabel(text: AppConfig.appName)),
        ),
      ),
    );
  }
}
