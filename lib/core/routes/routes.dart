import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/routes/slider_transition.dart';

/// Single place for navigation so screens/cubits never touch `Navigator`
/// directly.
class AppNavigation {
  AppNavigation._();

  static final GlobalKey<NavigatorState> navigationKey =
      GlobalKey<NavigatorState>();

  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static Future<T?>? pushRouteWidget<T>(
    Widget route, {
    Object? args,
    bool enableTransition = true,
    String? routeName,
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    final settings = RouteSettings(arguments: args, name: routeName);
    if (!enableTransition) {
      return navigationKey.currentState?.push<T>(
        MaterialPageRoute<T>(builder: (_) => route, settings: settings),
      );
    }
    return navigationKey.currentState?.push<T>(
      SliderTransitionPageRoute<T>(route: route, settings: settings),
    );
  }

  static Future<T?>? pushRouteWidgetReplacement<T extends Object?>(
    Widget route, {
    Object? args,
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    return navigationKey.currentState?.pushReplacement<T, Object?>(
      SliderTransitionPageRoute<T>(
        route: route,
        settings: RouteSettings(arguments: args),
      ),
    );
  }

  static Future<bool>? goBack() => navigationKey.currentState?.maybePop();

  static void goBackForce([Object? result]) =>
      navigationKey.currentState?.pop(result);

  /// Pops every route above the root (the tabbed home screen).
  static void goBackToRoot() =>
      navigationKey.currentState?.popUntil((route) => route.isFirst);
}
