import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_size.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order_validation.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/ticket_cubit.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/ticket_state.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';
import 'package:trading_app_flutter_assignment/features/widgets/buttons/ac_button.dart';

/// Submit button pinned under the form. Disabled until the order is valid,
/// shows a spinner while it is being placed and surfaces a failure reported by
/// the engine at submit time.
class TicketSubmitBar extends StatelessWidget {
  const TicketSubmitBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: AppSize.buttonSafePadding,
        child: BlocBuilder<TicketCubit, TicketState>(
          builder: (context, state) {
            final waitingForInput = state.validation.error == OrderError.empty;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state.submitError != null) ...[
                  _SubmitError(message: state.submitError!),
                  SizedBox(height: Responsive.gap(context, 8)),
                ],
                KButton(
                  text: waitingForInput
                      ? 'Enter quantity'
                      : '${state.side.label} ${state.symbol}',
                  backgroundColor: AppColors.forSide(state.side),
                  isLoader: state.isSubmitting,
                  onTap: state.canSubmit
                      ? context.read<TicketCubit>().submit
                      : null,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SubmitError extends StatelessWidget {
  const _SubmitError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Responsive.padding(context, mobile: 12)),
      decoration: BoxDecoration(
        color: AppColors.lossBg,
        borderRadius: BorderRadius.circular(
          Responsive.cardRadius(context, mobile: 10),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, size: 18, color: AppColors.loss),
          SizedBox(width: Responsive.gap(context, 8)),
          Expanded(
            child: KLabel(
              text: message,
              fontSize: 13,
              color: AppColors.loss,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
