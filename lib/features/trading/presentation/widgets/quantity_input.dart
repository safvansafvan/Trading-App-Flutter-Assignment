import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/extension/number_formate.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/core/utils/formatter.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/ticket_cubit.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/ticket_state.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';
import 'package:trading_app_flutter_assignment/features/widgets/input_fields/ac_textfield.dart';
import 'package:trading_app_flutter_assignment/features/widgets/states/k_chip.dart';

/// Quantity field with −/+ steppers, a "max" shortcut and the inline
/// validation error.
///
/// The cubit owns the text; this widget only owns the [TextEditingController]
/// (a framework object that needs disposing) and mirrors cubit-driven changes
/// (stepper / max) into it.
class QuantityInput extends StatefulWidget {
  const QuantityInput({super.key});

  @override
  State<QuantityInput> createState() => _QuantityInputState();
}

class _QuantityInputState extends State<QuantityInput> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: context.read<TicketCubit>().state.quantityText,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _mirror(String text) {
    if (_controller.text == text) return;
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TicketCubit>();
    final fieldHeight = Responsive.buttonHeight(context, mobile: 52);

    return BlocListener<TicketCubit, TicketState>(
      listenWhen: (previous, current) =>
          previous.quantityText != current.quantityText,
      listener: (context, state) => _mirror(state.quantityText),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const KLabel(
            text: 'Quantity',
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          SizedBox(height: Responsive.gap(context, 8)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StepButton(
                icon: Icons.remove,
                height: fieldHeight,
                tooltip: 'Decrease quantity',
                onTap: () => cubit.adjustQuantity(-1),
              ),
              SizedBox(width: Responsive.gap(context, 10)),
              Expanded(
                child: BlocSelector<TicketCubit, TicketState, String?>(
                  selector: (state) => state.validation.message,
                  builder: (context, error) => KTextField(
                    controller: _controller,
                    hint: 'Enter quantity',
                    errorText: error,
                    textAlign: TextAlign.center,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: true,
                      decimal: true,
                    ),
                    inputFormatters: AppInputFormatters.quantity,
                    onChanged: cubit.quantityChanged,
                  ),
                ),
              ),
              SizedBox(width: Responsive.gap(context, 10)),
              _StepButton(
                icon: Icons.add,
                height: fieldHeight,
                tooltip: 'Increase quantity',
                onTap: () => cubit.adjustQuantity(1),
              ),
            ],
          ),
          SizedBox(height: Responsive.gap(context, 8)),
          const _MaxShortcut(),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.height,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final double height;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(
      Responsive.cardRadius(context, mobile: 12),
    );
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.fieldBg,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: SizedBox(
            width: height,
            height: height,
            child: Icon(icon, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _MaxShortcut extends StatelessWidget {
  const _MaxShortcut();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<TicketCubit, TicketState, (int, OrderSide)>(
      selector: (state) => (state.maxQuantity, state.side),
      builder: (context, data) {
        final (max, side) = data;
        return Row(
          children: [
            Expanded(
              child: KLabel(
                text: side == OrderSide.buy
                    ? 'Affordable quantity'
                    : 'Quantity you can sell',
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            KChip(
              label: 'Max ${NumberFormate.indianGrouping(max)}',
              selected: false,
              onTap: max > 0 ? context.read<TicketCubit>().fillMax : null,
            ),
          ],
        );
      },
    );
  }
}
