import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/market_cubit.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/widgets/feed_settings_sheet.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/widgets/live_status_bar.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_appbar/app_bar_title.dart';
import 'package:trading_app_flutter_assignment/features/widgets/quote/quote_list_header.dart';
import 'package:trading_app_flutter_assignment/features/widgets/quote/quote_tile.dart';

/// Live overview of the 10 stocks.
///
/// This screen itself never rebuilds on a tick: the list is built once from
/// the (static) stock universe and each [QuoteTile] listens to its own symbol.
class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key, this.onStockTap});

  /// Called with the tapped symbol (opens the buy/sell ticket).
  final ValueChanged<String>? onStockTap;

  @override
  Widget build(BuildContext context) {
    final stocks = context.read<MarketCubit>().state.stocks;
    return Scaffold(
      appBar: AppBar(
        title: const KAppBarTitle(
          title: 'Markets',
          subtitle: 'NSE · simulated live feed',
        ),
        actions: [
          IconButton(
            tooltip: 'Feed settings',
            icon: const Icon(Icons.tune),
            onPressed: () => FeedSettingsSheet.show(context),
          ),
        ],
      ),
      body: Column(
        children: [
          const LiveStatusBar(),
          const QuoteListHeader(),
          Expanded(
            child: ListView.separated(
              itemCount: stocks.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final symbol = stocks[index].symbol;
                return QuoteTile(
                  key: ValueKey(symbol),
                  symbol: symbol,
                  onTap: onStockTap == null ? null : () => onStockTap!(symbol),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
