import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/cubit/watchlist_state.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/widgets/watchlist_actions.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/widgets/watchlist_header.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/widgets/watchlist_selector.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/widgets/watchlist_stock_list.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_appbar/app_bar_title.dart';
import 'package:trading_app_flutter_assignment/features/widgets/app_toast.dart';
import 'package:trading_app_flutter_assignment/features/widgets/loader/common_loader.dart';
import 'package:trading_app_flutter_assignment/features/widgets/states/empty_state.dart';

/// Create / rename / delete watchlists and manage the stocks inside them.
class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key, this.onStockTap});

  /// Called with the tapped symbol (opens the buy/sell ticket).
  final ValueChanged<String>? onStockTap;

  @override
  Widget build(BuildContext context) {
    return BlocListener<WatchlistCubit, WatchlistState>(
      listenWhen: (previous, current) =>
          current.message != null && previous.message != current.message,
      listener: (context, state) {
        final message = state.message!;
        if (message.isError) {
          AppToast.error(message.text);
        } else {
          AppToast.show(message: message.text);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const KAppBarTitle(
            title: 'Watchlist',
            subtitle: 'Your stocks, live',
          ),
          actions: [
            IconButton(
              tooltip: 'New watchlist',
              icon: const Icon(Icons.playlist_add),
              onPressed: () => WatchlistActions.create(context),
            ),
          ],
        ),
        body: BlocBuilder<WatchlistCubit, WatchlistState>(
          // Prices tick in the rows themselves; this builder only reacts to
          // structural changes (lists, selection, ordering), not to toasts.
          buildWhen: (previous, current) =>
              previous.status != current.status ||
              previous.watchlists != current.watchlists ||
              previous.selectedId != current.selectedId,
          builder: (context, state) {
            if (state.status == StateStatus.loading ||
                state.status == StateStatus.initial) {
              return const KLoader();
            }
            final selected = state.selected;
            if (selected == null) {
              return KEmptyState(
                icon: Icons.bookmark_border,
                title: 'No watchlists yet',
                subtitle:
                    'Create a watchlist to follow your favourite stocks at a glance.',
                actionLabel: 'Create watchlist',
                onAction: () => WatchlistActions.create(context),
              );
            }
            return Column(
              children: [
                WatchlistSelector(
                  watchlists: state.watchlists,
                  selectedId: selected.id,
                ),
                WatchlistHeader(watchlist: selected),
                Expanded(
                  child: selected.symbols.isEmpty
                      ? KEmptyState(
                          icon: Icons.show_chart,
                          title: 'This watchlist is empty',
                          subtitle: 'Add stocks to see their live prices here.',
                          actionLabel: 'Add stocks',
                          onAction: () =>
                              WatchlistActions.addStocks(context, selected),
                        )
                      : WatchlistStockList(
                          watchlist: selected,
                          onStockTap: onStockTap,
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
