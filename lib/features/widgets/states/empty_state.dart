import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_size.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';
import 'package:trading_app_flutter_assignment/features/widgets/buttons/ac_button.dart';

/// Centered illustration + message (+ optional call to action) shown when a
/// list has nothing to display.
class KEmptyState extends StatelessWidget {
  const KEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    final actionLabel = this.actionLabel;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          vertical: Responsive.paddingV(context, mobile: 36),
          horizontal: Responsive.padding(context, mobile: 28),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: Responsive.box(context, 72),
              height: Responsive.box(context, 72),
              decoration: const BoxDecoration(
                color: AppColors.lightPrimary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: Responsive.icon(context, 32),
                color: AppColors.primaryColor,
              ),
            ),
            AppSize.space16,
            KLabel(
              text: title,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              AppSize.space6,
              KLabel(
                text: subtitle,
                fontSize: 13,
                color: AppColors.textSecondary,
                textAlign: TextAlign.center,
                height: 1.4,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              AppSize.spaceMedium,
              SizedBox(
                width: Responsive.box(context, 200),
                child: KButton(text: actionLabel, onTap: onAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
