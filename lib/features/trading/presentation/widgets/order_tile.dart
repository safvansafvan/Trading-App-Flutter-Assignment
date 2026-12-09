import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/constants/app_data.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/extension/date_extension.dart';
import 'package:trading_app_flutter_assignment/core/extension/number_formate.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/widgets/side_badge.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

/// One row of the order history.
class OrderTile extends StatelessWidget {
  const OrderTile({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final pnl = order.realizedPnl;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.padding(context, mobile: 16),
        vertical: Responsive.paddingV(context, mobile: 12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SideBadge(side: order.side),
              SizedBox(width: Responsive.gap(context, 8)),
              Expanded(
                child: KLabel(
                  text: order.symbol,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              KLabel(
                text: order.value.format(),
                fontSize: 15,
                fontWeight: FontWeight.w800,
                tabular: true,
              ),
            ],
          ),
          SizedBox(height: Responsive.gap(context, 4)),
          Row(
            children: [
              Expanded(
                child: KLabel(
                  text:
                      '${NumberFormate.indianGrouping(order.quantity)} × '
                      '${order.price.format()}',
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  tabular: true,
                ),
              ),
              if (order.side == OrderSide.sell && pnl != null)
                KLabel(
                  text: 'P&L ${pnl.format(signed: true)}',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.forSign(pnl.paise),
                  tabular: true,
                ),
            ],
          ),
          SizedBox(height: Responsive.gap(context, 2)),
          KLabel(
            text: '${order.timestamp.toOrderTime()} $dot ${order.id}',
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
