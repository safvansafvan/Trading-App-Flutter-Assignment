import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/extension/number_formate.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/holdings/domain/entities/holding_position.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/cubit/holdings_cubit.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/cubit/holdings_state.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';
import 'package:trading_app_flutter_assignment/features/widgets/quote/price_flash.dart';

/// One holding: symbol, quantity, average cost, LTP, current value and P&L.
///
/// Selects only its own symbol's [HoldingPosition] from the cubit, so when
/// prices tick only the rows whose numbers changed are rebuilt.
class HoldingTile extends StatelessWidget {
  const HoldingTile({super.key, required this.symbol, this.onTap});

  final String symbol;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HoldingsCubit, HoldingsState, HoldingPosition?>(
      selector: (state) => state.positionOf(symbol),
      builder: (context, position) {
        if (position == null) return const SizedBox.shrink();
        final pnl = position.pnl;
        final color = AppColors.forSign(pnl.paise);
        return RepaintBoundary(
          child: InkWell(
            onTap: onTap,
            child: PriceFlash(
              price: position.ltp,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.padding(context, mobile: 16),
                  vertical: Responsive.paddingV(context, mobile: 12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: KLabel(
                            text: symbol,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        KLabel(
                          text: pnl.format(signed: true),
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: color,
                          tabular: true,
                        ),
                      ],
                    ),
                    SizedBox(height: Responsive.gap(context, 3)),
                    Row(
                      children: [
                        Expanded(
                          child: KLabel(
                            text:
                                '${NumberFormate.indianGrouping(position.quantity)} × '
                                '${position.averageCost.format()} avg',
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            tabular: true,
                          ),
                        ),
                        KLabel(
                          text: NumberFormate.percentFromBps(
                            position.pnlBps,
                            signed: true,
                          ),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: color,
                          tabular: true,
                        ),
                      ],
                    ),
                    SizedBox(height: Responsive.gap(context, 8)),
                    Row(
                      children: [
                        Expanded(
                          child: _Stat(
                            label: 'LTP',
                            value: position.ltp.format(),
                          ),
                        ),
                        Expanded(
                          child: _Stat(
                            label: 'Current value',
                            value: position.currentValue.format(),
                          ),
                        ),
                        Expanded(
                          child: _Stat(
                            label: 'Invested',
                            value: position.invested.format(),
                            alignEnd: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        KLabel(text: label, fontSize: 10.5, color: AppColors.textSecondary),
        SizedBox(height: Responsive.gap(context, 1)),
        KLabel(
          text: value,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          tabular: true,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
