import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';

class AppColors {
  AppColors._();

  // Brand
  static const primaryColor = Color(0xff2F5BEA);
  static const primaryColorDark = Color(0xff1E3FB0);
  static const lightPrimary = Color(0xffE8EEFD);

  // Surfaces
  static const backgroundColor = Colors.white;
  static const fieldBg = Color(0xffF4F5F8);
  static const cardBg = Color(0xffF8F9FB);
  static const logoBackgroundColor = Color(0xff1C1C1E);

  // Borders / dividers
  static const borderColor = Color(0xffE5E7EB);
  static const borderColor2 = Color(0xffEEF0F4);

  // Text
  static const textPrimary = Color(0xff1C1C1E);
  static const textSecondary = Color(0xff6B7280);
  static const secondaryColor = Color(0xff000000);

  // Market semantics (Indian convention: green = up, red = down)
  static const gain = Color(0xff0B8F5C);
  static const loss = Color(0xffD92D20);
  static const neutral = Color(0xff6B7280);

  static const gainBg = Color(0xffE6F6EE);
  static const lossBg = Color(0xffFDECEA);

  // Tick flash tints (applied with animated alpha)
  static const flashGain = Color(0xff12B76A);
  static const flashLoss = Color(0xffF04438);

  // Order sides
  static const buy = Color(0xff2F5BEA);
  static const sell = Color(0xffE5484D);

  static const warning = Color(0xffB54708);
  static const warningBg = Color(0xffFEF0C7);

  static Color forSide(OrderSide side) => side == OrderSide.buy ? buy : sell;

  /// Gain / loss / neutral colour for any signed value (price change, P&L).
  static Color forSign(num value) => value > 0
      ? gain
      : value < 0
      ? loss
      : neutral;
}
