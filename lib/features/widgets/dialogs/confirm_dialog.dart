import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

/// Yes/no confirmation. Resolves to `true` only when the user confirms.
class KConfirmDialog {
  KConfirmDialog._();

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: KLabel(text: title, fontSize: 17, fontWeight: FontWeight.w800),
        content: KLabel(
          text: message,
          fontSize: 14,
          color: AppColors.textSecondary,
          height: 1.4,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: KLabel(
              text: cancelLabel,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: KLabel(
              text: confirmLabel,
              fontWeight: FontWeight.w700,
              color: destructive ? AppColors.loss : AppColors.primaryColor,
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
