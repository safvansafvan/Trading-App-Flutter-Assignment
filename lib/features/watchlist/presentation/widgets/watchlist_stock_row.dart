import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';
import 'package:trading_app_flutter_assignment/features/widgets/quote/quote_tile.dart';

/// A live quote row inside a watchlist: swipe left to remove, drag the handle
/// to reorder, tap to trade.
class WatchlistStockRow extends StatelessWidget {
  const WatchlistStockRow({
    super.key,
    required this.symbol,
    required this.index,
    required this.onRemoved,
    this.onTap,
  });

  final String symbol;

  /// Position in the list; the drag handle needs it to start a reorder.
  final int index;
  final VoidCallback onRemoved;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('dismiss_$symbol'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemoved(),
      background: Container(
        color: AppColors.loss,
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(
          right: Responsive.padding(context, mobile: 20),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline, color: Colors.white),
            SizedBox(width: 6),
            KLabel(
              text: 'Remove',
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ],
        ),
      ),
      child: ColoredBox(
        color: AppColors.backgroundColor,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QuoteTile(
              symbol: symbol,
              onTap: onTap,
              trailing: ReorderableDragStartListener(
                index: index,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.drag_handle,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            const Divider(),
          ],
        ),
      ),
    );
  }
}
