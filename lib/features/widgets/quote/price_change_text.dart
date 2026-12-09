import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/extension/number_formate.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

/// `+12.30 (+0.92%)`, coloured by direction.
class PriceChangeText extends StatelessWidget {
  const PriceChangeText({
    super.key,
    required this.change,
    required this.changeBps,
    this.fontSize = 12,
    this.textAlign = TextAlign.end,
  });

  final Money change;
  final int changeBps;
  final double fontSize;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final amount = change.format(symbol: false, signed: true);
    final percent = NumberFormate.percentFromBps(changeBps, signed: true);
    return KLabel(
      text: '$amount ($percent)',
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      color: AppColors.forSign(change.paise),
      tabular: true,
      textAlign: textAlign,
      maxLines: 1,
    );
  }
}
