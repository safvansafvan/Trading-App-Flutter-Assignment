import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';

/// Briefly tints [child]'s background green (price went up) or red (price went
/// down) whenever [price] changes, then fades back to transparent.
///
/// The animation is driven by an [AnimationController] and an
/// [AnimatedBuilder], so only this subtree repaints while it plays; no widget
/// state is mutated through `setState`.
class PriceFlash extends StatefulWidget {
  const PriceFlash({
    super.key,
    required this.price,
    required this.child,
    this.duration = AppConfig.flashDuration,
    this.maxOpacity = 0.26,
    this.borderRadius,
  });

  final Money price;
  final Widget child;
  final Duration duration;
  final double maxOpacity;
  final BorderRadius? borderRadius;

  @override
  State<PriceFlash> createState() => _PriceFlashState();
}

class _PriceFlashState extends State<PriceFlash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1, // starts "finished": no flash on first build
  );

  Color _tint = Colors.transparent;

  @override
  void didUpdateWidget(PriceFlash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.price == widget.price) return;
    _tint = widget.price > oldWidget.price
        ? AppColors.flashGain
        : AppColors.flashLoss;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final fade = 1 - Curves.easeOut.transform(_controller.value);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: _tint.withValues(alpha: widget.maxOpacity * fade),
            borderRadius: widget.borderRadius,
          ),
          child: child,
        );
      },
    );
  }
}
