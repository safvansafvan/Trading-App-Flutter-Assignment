import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/routes/routes.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_size.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/market_cubit.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/cubit/stock_picker_cubit.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/widgets/picker_stock_tile.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_appbar/app_bar_title.dart';
import 'package:trading_app_flutter_assignment/features/widgets/buttons/ac_button.dart';

/// Lists the 10 available stocks so the user can tick the ones to add to a
/// watchlist. Stocks already in the list are shown but not selectable.
class StockPickerScreen extends StatelessWidget {
  const StockPickerScreen({
    super.key,
    required this.watchlistId,
    required this.watchlistName,
    required this.alreadyAdded,
  });

  final String watchlistId;
  final String watchlistName;
  final Set<String> alreadyAdded;

  @override
  Widget build(BuildContext context) {
    final stocks = context.read<MarketCubit>().state.stocks;
    return BlocProvider(
      create: (_) => StockPickerCubit(),
      child: Scaffold(
        appBar: AppBar(
          title: KAppBarTitle(title: 'Add stocks', subtitle: watchlistName),
        ),
        body: ListView.separated(
          itemCount: stocks.length,
          separatorBuilder: (_, _) => const Divider(),
          itemBuilder: (context, index) {
            final stock = stocks[index];
            return BlocSelector<StockPickerCubit, StockPickerState, bool>(
              selector: (state) => state.selected.contains(stock.symbol),
              builder: (context, isSelected) => PickerStockTile(
                key: ValueKey(stock.symbol),
                stock: stock,
                isAdded: alreadyAdded.contains(stock.symbol),
                isSelected: isSelected,
                onToggle: () =>
                    context.read<StockPickerCubit>().toggle(stock.symbol),
              ),
            );
          },
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: AppSize.buttonSafePadding,
            child: BlocBuilder<StockPickerCubit, StockPickerState>(
              builder: (context, state) => KButton(
                text: state.count == 0
                    ? 'Select stocks to add'
                    : 'Add ${state.count} stock${state.count == 1 ? '' : 's'}',
                onTap: state.count == 0
                    ? null
                    : () {
                        context.read<WatchlistCubit>().addSymbols(
                          watchlistId,
                          // keep the picker's display order, not tap order
                          stocks
                              .map((s) => s.symbol)
                              .where(state.selected.contains),
                        );
                        AppNavigation.goBack();
                      },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
