import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

/// Breakpoint-aware sizing helper.
///
/// The mobile branch of every method returns the plain ScreenUtil expression
/// (`size.sp`, `mobile.w`, `mobile.h`, `mobile.r`), so phone layouts scale the
/// way the design intends. The tablet branch returns a deliberately chosen
/// value instead of letting ScreenUtil's linear ratio stretch the phone design.
class Responsive {
  Responsive._();

  static const double tabletBreakpoint = 600;

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tabletBreakpoint;

  /// Text sizes.
  static double font(BuildContext context, double size, {double? tablet}) =>
      isTablet(context) ? (tablet ?? size * 1.2) : size.sp;

  /// Icon sizes.
  static double icon(BuildContext context, double size, {double? tablet}) =>
      isTablet(context) ? (tablet ?? size * 1.3) : size.sp;

  /// Horizontal padding / margin values.
  static double padding(
    BuildContext context, {
    double mobile = 16,
    double? tablet,
  }) => isTablet(context) ? (tablet ?? mobile * 1.5) : mobile.w;

  /// Vertical padding / margin values.
  static double paddingV(
    BuildContext context, {
    double mobile = 16,
    double? tablet,
  }) => isTablet(context) ? (tablet ?? mobile * 1.4) : mobile.h;

  /// Small internal gaps (between icon/text, list rows, etc).
  static double gap(BuildContext context, double size, {double? tablet}) =>
      isTablet(context) ? (tablet ?? size * 1.3) : size.sp;

  /// Card / container corner radius.
  static double cardRadius(
    BuildContext context, {
    double mobile = 10,
    double? tablet,
  }) => isTablet(context) ? (tablet ?? mobile * 1.4) : mobile.r;

  /// Primary button / input field height.
  static double buttonHeight(
    BuildContext context, {
    double mobile = 48,
    double? tablet,
  }) => isTablet(context) ? (tablet ?? mobile + 12) : mobile.h;

  /// Square icon-button / avatar / badge box size.
  static double box(BuildContext context, double mobile, {double? tablet}) =>
      isTablet(context) ? (tablet ?? mobile * 1.3) : mobile.w;

  /// Standard outer screen horizontal padding.
  static EdgeInsets screenPadding(BuildContext context, {double mobile = 16}) =>
      EdgeInsets.symmetric(horizontal: padding(context, mobile: mobile));

  /// Padding around bottom-pinned CTA buttons.
  static EdgeInsets buttonSafePadding(BuildContext context) =>
      EdgeInsets.symmetric(
        horizontal: padding(context, mobile: 16),
      ).copyWith(top: gap(context, 8), bottom: gap(context, 12));

  /// Gap widget, sized like [gap].
  static Gap gapBox(BuildContext context, double size, {double? tablet}) =>
      Gap(gap(context, size, tablet: tablet));
}
