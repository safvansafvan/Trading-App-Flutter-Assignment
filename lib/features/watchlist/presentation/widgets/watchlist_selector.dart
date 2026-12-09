import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/entities/watchlist.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/widgets/watchlist_actions.dart';
import 'package:trading_app_flutter_assignment/features/widgets/states/k_chip.dart';

/// Horizontally scrolling switcher between watchlists, with a "+ New" chip.
class WatchlistSelector extends StatelessWidget {
  const WatchlistSelector({
    super.key,
    required this.watchlists,
    required this.selectedId,
  });

  final List<Watchlist> watchlists;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Responsive.box(context, 48),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.padding(context, mobile: 16),
          vertical: Responsive.paddingV(context, mobile: 8),
        ),
        itemCount: watchlists.length + 1,
        separatorBuilder: (_, _) => SizedBox(width: Responsive.gap(context, 8)),
        itemBuilder: (context, index) {
          if (index == watchlists.length) {
            return KChip(
              label: '+ New',
              selected: false,
              onTap: () => WatchlistActions.create(context),
            );
          }
          final watchlist = watchlists[index];
          return KChip(
            key: ValueKey(watchlist.id),
            label: watchlist.name,
            selected: watchlist.id == selectedId,
            onTap: () =>
                context.read<WatchlistCubit>().selectWatchlist(watchlist.id),
          );
        },
      ),
    );
  }
}
