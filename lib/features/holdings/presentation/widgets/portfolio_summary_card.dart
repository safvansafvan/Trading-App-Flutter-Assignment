import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/extension/number_formate.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/holdings/domain/entities/portfolio.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/cubit/holdings_cubit.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/cubit/holdings_state.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

/// Totals at the top of the holdings screen: invested, current value and the
/// overall P&L (₹ and %). Rebuilds only when one of the totals changes.
class PortfolioSummaryCard extends StatelessWidget {
  const PortfolioSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HoldingsCubit, HoldingsState, PortfolioSummary>(
      selector: (state) => state.summary,
      builder: (context, summary) {
        final pnl = summary.pnl;
        final color = AppColors.forSign(pnl.paise);
        return Container(
          margin: EdgeInsets.all(Responsive.padding(context, mobile: 16)),
          padding: EdgeInsets.all(Responsive.padding(context, mobile: 16)),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(
              Responsive.cardRadius(context, mobile: 14),
            ),
            border: Border.all(color: AppColors.borderColor2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const KLabel(
                text: 'TOTAL P&L',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: AppColors.textSecondary,
              ),
              SizedBox(height: Responsive.gap(context, 4)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(
                    child: KLabel(
                      text: pnl.format(signed: true),
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: color,
                      tabular: true,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: Responsive.gap(context, 8)),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: KLabel(
                      text: NumberFormate.percentFromBps(
                        summary.pnlBps,
                        signed: true,
                      ),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: color,
                      tabular: true,
                    ),
                  ),
                ],
              ),
              SizedBox(height: Responsive.gap(context, 14)),
              Row(
                children: [
                  Expanded(
                    child: _Figure(
                      label: 'Invested',
                      value: summary.invested.format(),
                    ),
                  ),
                  Expanded(
                    child: _Figure(
                      label: 'Current value',
                      value: summary.currentValue.format(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KLabel(text: label, fontSize: 11, color: AppColors.textSecondary),
        SizedBox(height: Responsive.gap(context, 2)),
        KLabel(
          text: value,
          fontSize: 15,
          fontWeight: FontWeight.w800,
          tabular: true,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
