import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/di/dependency_injection.dart';
import 'package:trading_app_flutter_assignment/core/extension/date_extension.dart';
import 'package:trading_app_flutter_assignment/core/extension/number_formate.dart';
import 'package:trading_app_flutter_assignment/core/routes/routes.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_size.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/home/presentation/cubit/home_cubit.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/repository/trading_repository.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/orders_cubit.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/orders_state.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';
import 'package:trading_app_flutter_assignment/features/widgets/buttons/ac_button.dart';
import 'package:trading_app_flutter_assignment/features/widgets/states/summary_row.dart';

/// Shown after an order is filled: what was executed, at what price, and the
/// resulting wallet balance.
class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key, required this.order});

  final Order order;

  void _goTo(BuildContext context, HomeTab tab) {
    context.read<HomeCubit>().select(tab);
    AppNavigation.goBackToRoot();
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.forSide(order.side);
    final pnl = order.realizedPnl;

    return PopScope(
      // The ticket this replaced is gone; "back" returns to the home tabs.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) AppNavigation.goBackToRoot();
      },
      child: BlocProvider(
        create: (_) => OrdersCubit(repository: getIt<TradingRepository>()),
        child: Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(
                      Responsive.padding(context, mobile: 20),
                    ),
                    child: Column(
                      children: [
                        AppSize.spaceMedium,
                        Container(
                          width: Responsive.box(context, 72),
                          height: Responsive.box(context, 72),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: Responsive.icon(context, 40),
                            color: color,
                          ),
                        ),
                        AppSize.space16,
                        const KLabel(
                          text: 'Order executed',
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                        AppSize.space4,
                        KLabel(
                          text:
                              '${order.side.verb} ${NumberFormate.indianGrouping(order.quantity)} '
                              '${order.symbol} at ${order.price.format()}',
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          textAlign: TextAlign.center,
                        ),
                        AppSize.space24,
                        Container(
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
                              SummaryRow(label: 'Order ID', value: order.id),
                              SummaryRow(
                                label: 'Side',
                                value: order.side.label,
                                valueColor: color,
                              ),
                              SummaryRow(label: 'Stock', value: order.symbol),
                              SummaryRow(
                                label: 'Quantity',
                                value: NumberFormate.indianGrouping(
                                  order.quantity,
                                ),
                              ),
                              SummaryRow(
                                label: 'Executed price',
                                value: order.price.format(),
                              ),
                              const Divider(),
                              SummaryRow(
                                label: order.side == OrderSide.buy
                                    ? 'Total paid'
                                    : 'Total received',
                                value: order.value.format(),
                                emphasis: true,
                              ),
                              if (pnl != null)
                                SummaryRow(
                                  label: 'Realised P&L',
                                  value: pnl.format(signed: true),
                                  valueColor: AppColors.forSign(pnl.paise),
                                ),
                              const Divider(),
                              BlocSelector<OrdersCubit, OrdersState, Money>(
                                selector: (state) => state.balance,
                                builder: (context, balance) => SummaryRow(
                                  label: 'Available balance',
                                  value: balance.format(),
                                ),
                              ),
                              SummaryRow(
                                label: 'Time',
                                value: order.timestamp.toOrderTime(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: AppSize.buttonSafePadding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const KButton(
                        text: 'Done',
                        onTap: AppNavigation.goBackToRoot,
                      ),
                      AppSize.space8,
                      KButton(
                        text: 'View holdings',
                        isOutlined: true,
                        onTap: () => _goTo(context, HomeTab.holdings),
                      ),
                      AppSize.space8,
                      KButton(
                        text: 'View orders',
                        isOutlined: true,
                        borderColor: AppColors.textSecondary,
                        onTap: () => _goTo(context, HomeTab.orders),
                      ),
                    ],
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
