import 'package:flutter/widgets.dart';

class SliderTransitionPageRoute<T> extends PageRouteBuilder<T> {
  final Widget route;

  SliderTransitionPageRoute({required this.route, super.settings})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) => route,
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final tween = Tween(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
      );
}
