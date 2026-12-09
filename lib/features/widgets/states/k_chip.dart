import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

/// Pill used for tab-like selections (watchlist switcher, sort options,
/// tick-rate options).
class KChip extends StatelessWidget {
  const KChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.onLongPress,
    this.trailingIcon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(
      Responsive.cardRadius(context, mobile: 20),
    );
    final foreground = selected ? Colors.white : AppColors.textPrimary;
    return Material(
      color: selected ? AppColors.primaryColor : AppColors.fieldBg,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Responsive.padding(context, mobile: 14),
            vertical: Responsive.paddingV(context, mobile: 8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              KLabel(
                text: label,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: foreground,
              ),
              if (trailingIcon != null) ...[
                SizedBox(width: Responsive.gap(context, 4)),
                Icon(
                  trailingIcon,
                  size: Responsive.icon(context, 14),
                  color: foreground,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
