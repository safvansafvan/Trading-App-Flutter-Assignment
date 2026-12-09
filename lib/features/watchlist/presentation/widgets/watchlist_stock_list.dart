import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/entities/watchlist.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/widgets/watchlist_stock_row.dart';
import 'package:trading_app_flutter_assignment/features/widgets/app_toast.dart';
import 'package:trading_app_flutter_assignment/features/widgets/quote/quote_list_header.dart';

/// Reorderable list of live rows for one watchlist.
///
/// Each row is keyed by its **symbol** and resolves its price by symbol, so
/// reordering moves the row (and its live binding) together: a row can never
/// show another stock's tick.
class WatchlistStockList extends StatelessWidget {
  const WatchlistStockList({
    super.key,
    required this.watchlist,
    this.onStockTap,
  });

  final Watchlist watchlist;
  final ValueChanged<String>? onStockTap;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WatchlistCubit>();
    final symbols = watchlist.symbols;
    return Column(
      children: [
        const QuoteListHeader(trailingSpace: 36),
        Expanded(
          child: ReorderableListView.builder(
            buildDefaultDragHandles: false,
            itemCount: symbols.length,
            onReorder: (oldIndex, newIndex) =>
                cubit.reorder(watchlist.id, oldIndex, newIndex),
            proxyDecorator: (child, index, animation) => Material(
              elevation: 6,
              color: AppColors.backgroundColor,
              child: child,
            ),
            itemBuilder: (context, index) {
              final symbol = symbols[index];
              return WatchlistStockRow(
                key: ValueKey(symbol),
                symbol: symbol,
                index: index,
                onTap: onStockTap == null ? null : () => onStockTap!(symbol),
                onRemoved: () {
                  cubit.removeSymbol(watchlist.id, symbol);
                  AppToast.show(
                    message: '$symbol removed from ${watchlist.name}',
                    icon: Icons.delete_outline,
                    actionLabel: 'Undo',
                    onAction: () =>
                        cubit.restoreSymbol(watchlist.id, symbol, index),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
