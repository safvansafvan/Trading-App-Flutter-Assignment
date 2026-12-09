import 'package:flutter/services.dart';

class AppInputFormatters {
  AppInputFormatters._();

  /// Lets the user type digits, `.` and `-` so that fractional and negative
  /// quantities reach the validator and produce an inline error (instead of
  /// being silently swallowed), while still blocking letters and symbols.
  static final List<TextInputFormatter> quantity = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
    LengthLimitingTextInputFormatter(10),
  ];
}
