import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';

class KLoader extends StatelessWidget {
  const KLoader({super.key, this.strokeWidth, this.color});

  final double? strokeWidth;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth ?? 2.5,
        valueColor: AlwaysStoppedAnimation(color ?? AppColors.primaryColor),
      ),
    );
  }
}
