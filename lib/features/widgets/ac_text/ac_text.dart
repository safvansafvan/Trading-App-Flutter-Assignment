import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_theme.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';

/// The one text widget used across the app, so size/weight/colour decisions
/// live in a single place.
class KLabel extends StatelessWidget {
  final String text;
  final double? fontSize;
  final Color? color;
  final double? height;
  final FontWeight? fontWeight;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final double? letterSpacing;

  /// Use fixed-width digits. Turn on for anything that ticks (prices, P&L) so
  /// the text does not wobble horizontally as digits change.
  final bool tabular;

  const KLabel({
    super.key,
    required this.text,
    this.style,
    this.fontSize,
    this.fontWeight,
    this.color,
    this.textAlign,
    this.height,
    this.maxLines,
    this.overflow,
    this.letterSpacing,
    this.tabular = false,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle =
        style ??
        TextStyle(
          color: color ?? AppColors.textPrimary,
          fontSize: Responsive.font(context, fontSize ?? 14),
          fontWeight: fontWeight ?? FontWeight.w500,
          height: height,
          letterSpacing: letterSpacing,
          fontFeatures: tabular ? AppTheme.tabularFigures : null,
        );

    return Text(
      text,
      style: textStyle,
      textAlign: textAlign ?? TextAlign.start,
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
    );
  }
}
