import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/routes/routes.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/entities/watchlist.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/screens/stock_picker_screen.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/widgets/watchlist_name_dialog.dart';
import 'package:trading_app_flutter_assignment/features/widgets/dialogs/confirm_dialog.dart';

/// User-initiated watchlist operations that need a dialog or a screen first.
/// Kept in one place so the app bar, header and empty states behave the same.
class WatchlistActions {
  WatchlistActions._();

  static Future<void> create(BuildContext context) async {
    final cubit = context.read<WatchlistCubit>();
    final name = await WatchlistNameDialog.show(
      context,
      title: 'New watchlist',
      confirmLabel: 'Create',
      existingNames: cubit.state.watchlists.map((w) => w.name).toList(),
    );
    if (name != null) await cubit.createWatchlist(name);
  }

  static Future<void> rename(BuildContext context, Watchlist watchlist) async {
    final cubit = context.read<WatchlistCubit>();
    final name = await WatchlistNameDialog.show(
      context,
      title: 'Rename watchlist',
      confirmLabel: 'Save',
      initialName: watchlist.name,
      existingNames: cubit.state.watchlists
          .where((w) => w.id != watchlist.id)
          .map((w) => w.name)
          .toList(),
    );
    if (name != null) await cubit.renameWatchlist(watchlist.id, name);
  }

  static Future<void> delete(BuildContext context, Watchlist watchlist) async {
    final cubit = context.read<WatchlistCubit>();
    final confirmed = await KConfirmDialog.show(
      context,
      title: 'Delete "${watchlist.name}"?',
      message: watchlist.symbols.isEmpty
          ? 'This watchlist will be removed.'
          : 'This watchlist and its ${watchlist.symbols.length} '
                'stock${watchlist.symbols.length == 1 ? '' : 's'} will be removed.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (confirmed) await cubit.deleteWatchlist(watchlist.id);
  }

  static void addStocks(BuildContext context, Watchlist watchlist) {
    AppNavigation.pushRouteWidget(
      StockPickerScreen(
        watchlistId: watchlist.id,
        watchlistName: watchlist.name,
        alreadyAdded: watchlist.symbols.toSet(),
      ),
    );
  }
}
