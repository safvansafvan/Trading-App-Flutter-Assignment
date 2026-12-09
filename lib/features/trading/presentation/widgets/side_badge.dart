import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

/// Small BUY / SELL pill.
class SideBadge extends StatelessWidget {
  const SideBadge({super.key, required this.side});

  final OrderSide side;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.forSide(side);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(5),
      ),
      child: KLabel(
        text: side.verb,
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.5,
        color: color,
      ),
    );
  }
}
