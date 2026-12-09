import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

/// Primary button. A `null` [onTap] renders the disabled style; [isLoader]
/// swaps the label for a spinner and ignores taps (no double submits).
class KButton extends StatelessWidget {
  const KButton({
    super.key,
    required this.text,
    this.onTap,
    this.icon,
    this.height,
    this.isLoader = false,
    this.isOutlined = false,
    this.backgroundColor = AppColors.primaryColor,
    this.textColor = Colors.white,
    this.borderColor,
  });

  final String text;
  final VoidCallback? onTap;
  final IconData? icon;
  final double? height;
  final bool isLoader;
  final bool isOutlined;
  final Color backgroundColor;
  final Color textColor;
  final Color? borderColor;

  bool get _enabled => onTap != null && !isLoader;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(Responsive.cardRadius(context));
    final fill = isOutlined
        ? Colors.transparent
        : (_enabled || isLoader
              ? backgroundColor
              : backgroundColor.withValues(alpha: 0.35));
    final foreground = isOutlined
        ? (borderColor ?? backgroundColor)
        : textColor;

    return SizedBox(
      width: double.infinity,
      height: height ?? Responsive.buttonHeight(context),
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: isOutlined
              ? BorderSide(color: borderColor ?? backgroundColor, width: 1.2)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: _enabled
              ? () {
                  HapticFeedback.lightImpact();
                  onTap!.call();
                }
              : null,
          child: Center(
            child: isLoader
                ? SizedBox(
                    width: Responsive.icon(context, 20),
                    height: Responsive.icon(context, 20),
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor: AlwaysStoppedAnimation(foreground),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(
                          icon,
                          color: foreground,
                          size: Responsive.icon(context, 18),
                        ),
                        SizedBox(width: Responsive.gap(context, 6)),
                      ],
                      Flexible(
                        child: KLabel(
                          text: text,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: foreground,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
