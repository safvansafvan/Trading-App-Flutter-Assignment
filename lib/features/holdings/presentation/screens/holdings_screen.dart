import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/cubit/holdings_cubit.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/cubit/holdings_state.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/widgets/holding_tile.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/widgets/holdings_sort_bar.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/widgets/portfolio_summary_card.dart';
import 'package:trading_app_flutter_assignment/features/home/presentation/cubit/home_cubit.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_appbar/app_bar_title.dart';
import 'package:trading_app_flutter_assignment/features/widgets/states/empty_state.dart';

/// Portfolio overview: totals on top, then one live row per holding.
///
/// Three independent listeners keep rebuilds narrow:
///  * the list itself rebuilds only when the *set or order* of symbols changes;
///  * each [HoldingTile] rebuilds only when its own numbers change;
///  * the summary card rebuilds only when a total changes.
class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({super.key, this.onStockTap});

  /// Called with the tapped symbol (opens the buy/sell ticket).
  final ValueChanged<String>? onStockTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BlocSelector<HoldingsCubit, HoldingsState, int>(
          selector: (state) => state.positions.length,
          builder: (context, count) => KAppBarTitle(
            title: 'Holdings',
            subtitle: count == 0
                ? 'Your portfolio'
                : '$count stock${count == 1 ? '' : 's'} · live P&L',
          ),
        ),
      ),
      body: BlocBuilder<HoldingsCubit, HoldingsState>(
        buildWhen: (previous, current) => previous.isEmpty != current.isEmpty,
        builder: (context, state) {
          if (state.isEmpty) {
            return KEmptyState(
              icon: Icons.pie_chart_outline,
              title: 'No holdings yet',
              subtitle: 'Stocks you buy appear here with live profit and loss.',
              actionLabel: 'Explore market',
              onAction: () => context.read<HomeCubit>().select(HomeTab.market),
            );
          }
          return Column(
            children: [
              const PortfolioSummaryCard(),
              const HoldingsSortBar(),
              const Divider(),
              Expanded(child: _HoldingsList(onStockTap: onStockTap)),
            ],
          );
        },
      ),
    );
  }
}

class _HoldingsList extends StatelessWidget {
  const _HoldingsList({this.onStockTap});

  final ValueChanged<String>? onStockTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HoldingsCubit, HoldingsState>(
      // Rebuild the list only when the set / order of rows changes.
      buildWhen: (previous, current) =>
          !listEquals(previous.symbols, current.symbols),
      builder: (context, state) {
        final symbols = state.symbols;
        return ListView.separated(
          itemCount: symbols.length,
          separatorBuilder: (_, _) => const Divider(),
          // Keeps each row's element (and its flash animation) attached to its
          // symbol when a re-sort moves it.
          findItemIndexCallback: (key) {
            final index = symbols.indexOf((key as ValueKey<String>).value);
            return index < 0 ? null : index;
          },
          itemBuilder: (context, index) {
            final symbol = symbols[index];
            return HoldingTile(
              key: ValueKey(symbol),
              symbol: symbol,
              onTap: onStockTap == null ? null : () => onStockTap!(symbol),
            );
          },
        );
      },
    );
  }
}
