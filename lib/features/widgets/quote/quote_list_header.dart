import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

/// Column captions above a list of [QuoteTile]s.
class QuoteListHeader extends StatelessWidget {
  const QuoteListHeader({super.key, this.trailingSpace = 0});

  /// Width reserved at the end so captions line up with rows that have a
  /// trailing widget (drag handle).
  final double trailingSpace;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cardBg,
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.padding(context, mobile: 16),
        vertical: Responsive.paddingV(context, mobile: 6),
      ),
      child: Row(
        children: [
          const Expanded(child: _Caption('SYMBOL')),
          const _Caption('LTP  ·  CHANGE'),
          SizedBox(width: trailingSpace),
        ],
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return KLabel(
      text: text,
      fontSize: 10,
      fontWeight: FontWeight.w700,
      color: AppColors.textSecondary,
      letterSpacing: 0.6,
    );
  }
}
