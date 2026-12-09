import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/screens/holdings_screen.dart';
import 'package:trading_app_flutter_assignment/features/home/presentation/cubit/home_cubit.dart';
import 'package:trading_app_flutter_assignment/features/home/presentation/widgets/home_bottom_bar.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/screens/market_screen.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/screens/orders_screen.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/screens/ticket_screen.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/screens/watchlist_screen.dart';

/// Root screen: bottom navigation over the app's main tabs.
///
/// Only the visible tab is built. Returning to a tab rebuilds it from the
/// current cubit state, so it can never show prices from when it was last on
/// screen, and hidden tabs cost nothing while prices tick.
///
/// This is also where screens are wired together: tapping a stock anywhere
/// opens the ticket, without the tabs knowing about each other.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static void _openTicket(String symbol) => TicketScreen.open(symbol);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeTab>(
      builder: (context, tab) => Scaffold(
        body: switch (tab) {
          HomeTab.market => const MarketScreen(onStockTap: _openTicket),
          HomeTab.watchlist => const WatchlistScreen(onStockTap: _openTicket),
          HomeTab.holdings => const HoldingsScreen(onStockTap: _openTicket),
          HomeTab.orders => const OrdersScreen(),
        },
        bottomNavigationBar: HomeBottomBar(
          selected: tab,
          onSelected: context.read<HomeCubit>().select,
        ),
      ),
    );
  }
}
