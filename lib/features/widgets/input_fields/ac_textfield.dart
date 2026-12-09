import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';

/// App-styled text field. Validation is either driven by a `validator` inside
/// a `Form`, or by an externally supplied [errorText] (cubit-driven forms).
class KTextField extends StatelessWidget {
  const KTextField({
    super.key,
    this.controller,
    this.hint,
    this.label,
    this.errorText,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.autofocus = false,
    this.maxLength,
    this.autovalidateMode,
    this.textAlign = TextAlign.start,
    this.prefixText,
    this.fontSize = 15,
    this.fontWeight = FontWeight.w600,
  });

  final TextEditingController? controller;
  final String? hint;
  final String? label;
  final String? errorText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final bool autofocus;
  final int? maxLength;
  final AutovalidateMode? autovalidateMode;
  final TextAlign textAlign;
  final String? prefixText;
  final double fontSize;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(
      Responsive.cardRadius(context, mobile: 12),
    );
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color, width: width),
        );

    return TextFormField(
      controller: controller,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textInputAction: textInputAction,
      autofocus: autofocus,
      maxLength: maxLength,
      autovalidateMode: autovalidateMode,
      textAlign: textAlign,
      cursorColor: AppColors.primaryColor,
      style: TextStyle(
        fontSize: Responsive.font(context, fontSize),
        fontWeight: fontWeight,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        errorMaxLines: 3,
        prefixText: prefixText,
        counterText: '',
        filled: true,
        fillColor: AppColors.fieldBg,
        contentPadding: EdgeInsets.symmetric(
          horizontal: Responsive.padding(context, mobile: 14),
          vertical: Responsive.paddingV(context, mobile: 14),
        ),
        hintStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
        enabledBorder: border(AppColors.borderColor),
        focusedBorder: border(AppColors.primaryColor, 1.6),
        errorBorder: border(AppColors.loss),
        focusedErrorBorder: border(AppColors.loss, 1.6),
      ),
    );
  }
}
