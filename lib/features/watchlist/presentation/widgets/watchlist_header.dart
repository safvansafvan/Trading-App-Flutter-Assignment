import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/entities/watchlist.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/widgets/watchlist_actions.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

enum _WatchlistMenu { rename, delete }

/// Name + stock count of the open watchlist, with add / rename / delete.
class WatchlistHeader extends StatelessWidget {
  const WatchlistHeader({super.key, required this.watchlist});

  final Watchlist watchlist;

  @override
  Widget build(BuildContext context) {
    final count = watchlist.symbols.length;
    return Container(
      color: AppColors.cardBg,
      padding: EdgeInsets.only(
        left: Responsive.padding(context, mobile: 16),
        right: Responsive.padding(context, mobile: 4),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KLabel(
                  text: watchlist.name,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                KLabel(
                  text: count == 0
                      ? 'No stocks'
                      : '$count stock${count == 1 ? '' : 's'} · drag ≡ to reorder · swipe to remove',
                  fontSize: 10.5,
                  color: AppColors.textSecondary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: () => WatchlistActions.addStocks(context, watchlist),
            icon: const Icon(Icons.add, size: 18),
            label: const KLabel(
              text: 'Add',
              fontWeight: FontWeight.w700,
              color: AppColors.primaryColor,
            ),
          ),
          PopupMenuButton<_WatchlistMenu>(
            tooltip: 'Watchlist options',
            icon: const Icon(Icons.more_vert, size: 20),
            onSelected: (action) => switch (action) {
              _WatchlistMenu.rename => WatchlistActions.rename(
                context,
                watchlist,
              ),
              _WatchlistMenu.delete => WatchlistActions.delete(
                context,
                watchlist,
              ),
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _WatchlistMenu.rename,
                child: KLabel(text: 'Rename'),
              ),
              PopupMenuItem(
                value: _WatchlistMenu.delete,
                child: KLabel(text: 'Delete', color: AppColors.loss),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
