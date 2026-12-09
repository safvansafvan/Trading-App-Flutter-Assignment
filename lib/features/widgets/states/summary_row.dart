import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

/// `label ........ value` line used in summary cards.
class SummaryRow extends StatelessWidget {
  const SummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasis = false,
  });

  final String label;
  final String value;
  final Color? valueColor;

  /// Larger, bolder value for the line that matters most.
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: Responsive.paddingV(context, mobile: 5),
      ),
      child: Row(
        children: [
          Expanded(
            child: KLabel(
              text: label,
              fontSize: emphasis ? 14 : 13,
              fontWeight: emphasis ? FontWeight.w700 : FontWeight.w500,
              color: emphasis ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
          KLabel(
            text: value,
            fontSize: emphasis ? 17 : 14,
            fontWeight: emphasis ? FontWeight.w800 : FontWeight.w600,
            color: valueColor,
            tabular: true,
          ),
        ],
      ),
    );
  }
}
