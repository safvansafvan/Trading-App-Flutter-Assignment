import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/quote.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/market_cubit.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/market_state.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';
import 'package:trading_app_flutter_assignment/features/widgets/quote/price_change_text.dart';
import 'package:trading_app_flutter_assignment/features/widgets/quote/price_flash.dart';

/// One live price row: symbol, name, LTP, change and change %.
///
/// The tile is bound to its [symbol] (not to an index or a shared value) and
/// selects only that symbol's [Quote] from [MarketCubit]. Consequences:
///  * a tick for another stock never rebuilds this row;
///  * after a reorder the row keeps showing its own stock's price;
///  * two lists showing the same stock always show identical prices.
class QuoteTile extends StatelessWidget {
  const QuoteTile({super.key, required this.symbol, this.onTap, this.trailing});

  final String symbol;
  final VoidCallback? onTap;

  /// Extra widget at the end of the row (e.g. a drag handle).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final name = context.read<MarketCubit>().state.stockOf(symbol)?.name ?? '';
    return BlocSelector<MarketCubit, MarketState, Quote?>(
      selector: (state) => state.quotes[symbol],
      builder: (context, quote) {
        if (quote == null) return const SizedBox.shrink();
        return RepaintBoundary(
          child: InkWell(
            onTap: onTap,
            child: PriceFlash(
              price: quote.ltp,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.padding(context, mobile: 16),
                  vertical: Responsive.paddingV(context, mobile: 10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          KLabel(
                            text: symbol,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: Responsive.gap(context, 2)),
                          KLabel(
                            text: name,
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        KLabel(
                          text: quote.ltp.format(),
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          tabular: true,
                        ),
                        SizedBox(height: Responsive.gap(context, 2)),
                        PriceChangeText(
                          change: quote.change,
                          changeBps: quote.changeBps,
                        ),
                      ],
                    ),
                    if (trailing != null) ...[
                      SizedBox(width: Responsive.gap(context, 6)),
                      trailing!,
                    ],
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
