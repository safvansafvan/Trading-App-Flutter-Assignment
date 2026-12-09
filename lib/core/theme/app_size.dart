import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

class AppSize {
  AppSize._();

  // Spacing
  static final space4 = Gap(4.sp);
  static final space6 = Gap(6.sp);
  static final space8 = Gap(8.sp);
  static final spaceSmall = Gap(10.sp);
  static final space12 = Gap(12.sp);
  static final space14 = Gap(14.sp);
  static final space16 = Gap(16.sp);
  static final spaceMedium = Gap(20.sp);
  static final space24 = Gap(24.sp);
  static final spaceSemiLarge = Gap(30.sp);
  static final space40 = Gap(40.sp);

  // Breakpoints
  static double getWidth(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static bool isMobile(BuildContext context) => getWidth(context) < 600;
  static bool isTablet(BuildContext context) => getWidth(context) >= 900;

  // Padding
  static const defaultPaddingAll = EdgeInsets.all(8);
  static const paddingAll12 = EdgeInsets.all(12);
  static const paddingAll14 = EdgeInsets.all(14);
  static const paddingAll16 = EdgeInsets.all(16);

  static final buttonSafePadding = const EdgeInsets.symmetric(
    horizontal: 16,
  ).copyWith(top: 8.h, bottom: 12.h);

  // Border radius
  static final defaultBorderRadiusAll = BorderRadius.all(Radius.circular(8.r));
  static final borderRadiusAll12 = BorderRadius.all(Radius.circular(12.r));
  static final borderRadiusAll14 = BorderRadius.all(Radius.circular(14.r));

  static const defaultLightStatusBar = SystemUiOverlayStyle(
    statusBarColor: Colors.white,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  );
}
