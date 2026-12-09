import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/quote.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/ticket_cubit.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/ticket_state.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';
import 'package:trading_app_flutter_assignment/features/widgets/quote/price_change_text.dart';
import 'package:trading_app_flutter_assignment/features/widgets/quote/price_flash.dart';

/// Live LTP of the stock being traded, flashing green / red as it ticks.
class TicketPriceHeader extends StatelessWidget {
  const TicketPriceHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<TicketCubit, TicketState, Quote?>(
      selector: (state) => state.quote,
      builder: (context, quote) {
        final radius = BorderRadius.circular(
          Responsive.cardRadius(context, mobile: 14),
        );
        return ClipRRect(
          borderRadius: radius,
          child: PriceFlash(
            price: quote?.ltp ?? Money.zero,
            child: Container(
              padding: EdgeInsets.all(Responsive.padding(context, mobile: 16)),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.borderColor),
                borderRadius: radius,
              ),
              child: quote == null
                  ? const KLabel(
                      text: 'Live price unavailable',
                      color: AppColors.textSecondary,
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const KLabel(
                                text: 'LAST TRADED PRICE',
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: AppColors.textSecondary,
                              ),
                              SizedBox(height: Responsive.gap(context, 4)),
                              KLabel(
                                text: quote.ltp.format(),
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                tabular: true,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const _LivePill(),
                            SizedBox(height: Responsive.gap(context, 6)),
                            PriceChangeText(
                              change: quote.change,
                              changeBps: quote.changeBps,
                              fontSize: 13,
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _LivePill extends StatelessWidget {
  const _LivePill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.gainBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 7, color: AppColors.gain),
          SizedBox(width: 4),
          KLabel(
            text: 'LIVE',
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: AppColors.gain,
            letterSpacing: 0.5,
          ),
        ],
      ),
    );
  }
}
