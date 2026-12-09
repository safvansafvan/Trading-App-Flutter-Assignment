import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/extension/string_ext.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/utils/validation/validation.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';
import 'package:trading_app_flutter_assignment/features/widgets/input_fields/ac_textfield.dart';

/// Dialog to name (or rename) a watchlist. Resolves to the cleaned-up name, or
/// `null` if cancelled. Validation errors are shown inline by the [Form].
class WatchlistNameDialog extends StatefulWidget {
  const WatchlistNameDialog({
    super.key,
    required this.title,
    required this.confirmLabel,
    required this.existingNames,
    this.initialName = '',
  });

  final String title;
  final String confirmLabel;
  final String initialName;

  /// Names that are already taken (excluding the one being renamed).
  final List<String> existingNames;

  static Future<String?> show(
    BuildContext context, {
    required String title,
    required String confirmLabel,
    required List<String> existingNames,
    String initialName = '',
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => WatchlistNameDialog(
        title: title,
        confirmLabel: confirmLabel,
        existingNames: existingNames,
        initialName: initialName,
      ),
    );
  }

  @override
  State<WatchlistNameDialog> createState() => _WatchlistNameDialogState();
}

class _WatchlistNameDialogState extends State<WatchlistNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_controller.text.normalizedSpaces());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: KLabel(
        text: widget.title,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
      content: Form(
        key: _formKey,
        child: KTextField(
          controller: _controller,
          hint: 'e.g. Banking stocks',
          autofocus: true,
          maxLength: AppConfig.maxWatchlistNameLength + 8,
          textInputAction: TextInputAction.done,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) => Validation.watchlistName(
            value,
            existingNames: widget.existingNames,
          ),
          onSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const KLabel(
            text: 'Cancel',
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
        TextButton(
          onPressed: _submit,
          child: KLabel(
            text: widget.confirmLabel,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryColor,
          ),
        ),
      ],
    );
  }
}
