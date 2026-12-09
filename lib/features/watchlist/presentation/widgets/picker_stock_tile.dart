import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/stock.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/market_cubit.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/market_state.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

/// One selectable row of the stock picker. Stocks already in the watchlist are
/// shown as "Added" and cannot be picked again.
class PickerStockTile extends StatelessWidget {
  const PickerStockTile({
    super.key,
    required this.stock,
    required this.isAdded,
    required this.isSelected,
    required this.onToggle,
  });

  final Stock stock;
  final bool isAdded;
  final bool isSelected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final muted = isAdded;
    return InkWell(
      onTap: isAdded ? null : onToggle,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.padding(context, mobile: 16),
          vertical: Responsive.paddingV(context, mobile: 10),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KLabel(
                    text: stock.symbol,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: muted ? AppColors.textSecondary : null,
                  ),
                  KLabel(
                    text: stock.name,
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            BlocSelector<MarketCubit, MarketState, Money?>(
              selector: (state) => state.quotes[stock.symbol]?.ltp,
              builder: (context, ltp) => KLabel(
                text: ltp?.format() ?? '—',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: muted ? AppColors.textSecondary : null,
                tabular: true,
              ),
            ),
            SizedBox(width: Responsive.gap(context, 12)),
            if (isAdded)
              const SizedBox(
                width: 28,
                child: Icon(
                  Icons.check,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              )
            else
              Checkbox(
                value: isSelected,
                onChanged: (_) => onToggle(),
                activeColor: AppColors.primaryColor,
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
      ),
    );
  }
}
