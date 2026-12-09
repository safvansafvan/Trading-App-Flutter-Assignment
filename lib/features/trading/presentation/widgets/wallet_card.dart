import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/orders_cubit.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/orders_state.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

/// Wallet balance banner.
class WalletCard extends StatelessWidget {
  const WalletCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.all(Responsive.padding(context, mobile: 16)),
      padding: EdgeInsets.all(Responsive.padding(context, mobile: 16)),
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.circular(
          Responsive.cardRadius(context, mobile: 14),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.account_balance_wallet_outlined,
            color: Colors.white,
          ),
          SizedBox(width: Responsive.gap(context, 12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const KLabel(
                  text: 'Available balance',
                  fontSize: 12,
                  color: Colors.white70,
                ),
                SizedBox(height: Responsive.gap(context, 2)),
                BlocSelector<OrdersCubit, OrdersState, Money>(
                  selector: (state) => state.balance,
                  builder: (context, balance) => KLabel(
                    text: balance.format(),
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    tabular: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
