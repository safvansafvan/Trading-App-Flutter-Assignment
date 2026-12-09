import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/extension/number_formate.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order_validation.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/ticket_cubit.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/ticket_state.dart';
import 'package:trading_app_flutter_assignment/features/widgets/states/summary_row.dart';

/// Live projection of the order: `quantity × LTP`, available balance and what
/// the account looks like afterwards. Re-computed on every price tick.
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({super.key});

  static const _dash = '—';

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TicketCubit, TicketState>(
      builder: (context, state) {
        final value = state.orderValue;
        final unaffordable =
            state.validation.error == OrderError.insufficientBalance;
        final isBuy = state.side == OrderSide.buy;

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: Responsive.padding(context, mobile: 16),
            vertical: Responsive.paddingV(context, mobile: 8),
          ),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(
              Responsive.cardRadius(context, mobile: 14),
            ),
            border: Border.all(color: AppColors.borderColor2),
          ),
          child: Column(
            children: [
              SummaryRow(
                label: 'Price (LTP)',
                value: state.ltp?.format() ?? _dash,
              ),
              SummaryRow(
                label: 'Quantity',
                value: state.validation.quantity == null
                    ? _dash
                    : NumberFormate.indianGrouping(state.validation.quantity!),
              ),
              const Divider(),
              SummaryRow(
                label: isBuy ? 'Order value' : 'Estimated proceeds',
                value: value?.format() ?? _dash,
                emphasis: true,
                valueColor: unaffordable ? AppColors.loss : null,
              ),
              const Divider(),
              if (isBuy) ...[
                SummaryRow(
                  label: 'Available balance',
                  value: state.balance.format(),
                ),
                SummaryRow(
                  label: 'Balance after order',
                  value: state.validation.isValid && value != null
                      ? (state.balance - value).format()
                      : _dash,
                ),
              ] else ...[
                SummaryRow(
                  label: 'Shares held',
                  value: NumberFormate.indianGrouping(state.heldQuantity),
                ),
                SummaryRow(
                  label: 'Average cost',
                  value: state.averageCost?.format() ?? _dash,
                ),
                SummaryRow(
                  label: 'Available balance',
                  value: state.balance.format(),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
