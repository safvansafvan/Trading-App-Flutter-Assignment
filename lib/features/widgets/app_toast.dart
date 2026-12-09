import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/routes/routes.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

/// Floating snackbar that can be raised from anywhere (cubit listeners,
/// callbacks) because it goes through the app-level messenger key.
class AppToast {
  AppToast._();

  static void show({
    required String message,
    IconData icon = Icons.check_circle_outline,
    Color backgroundColor = const Color(0xFF1E1E1E),
    Duration duration = const Duration(seconds: 2),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = AppNavigation.messengerKey.currentState;
    if (messenger == null) return;
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          duration: duration,
          behavior: SnackBarBehavior.floating,
          backgroundColor: backgroundColor,
          elevation: 0,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          action: actionLabel != null && onAction != null
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: Colors.white,
                  onPressed: onAction,
                )
              : null,
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: KLabel(
                  text: message,
                  fontSize: 13,
                  color: Colors.white,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      );
  }

  static void error(String message) => show(
    message: message,
    icon: Icons.error_outline,
    backgroundColor: AppColors.loss,
    duration: const Duration(seconds: 3),
  );
}
