import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/cubit/holdings_cubit.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/cubit/holdings_state.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';
import 'package:trading_app_flutter_assignment/features/widgets/states/k_chip.dart';

/// "Sort by  [P&L ↓] [Symbol] [Value]". Tapping the active chip flips it.
class HoldingsSortBar extends StatelessWidget {
  const HoldingsSortBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HoldingsCubit, HoldingsState, (HoldingSortField, bool)>(
      selector: (state) => (state.sortField, state.ascending),
      builder: (context, sort) {
        final (field, ascending) = sort;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            Responsive.padding(context, mobile: 16),
            0,
            Responsive.padding(context, mobile: 16),
            Responsive.paddingV(context, mobile: 8),
          ),
          // A Wrap, not a Row: on narrow screens or with a large system font
          // the chips flow onto a second line instead of overflowing.
          child: SizedBox(
            // Full width, so the chips stay left-aligned under the summary.
            width: double.infinity,
            child: Wrap(
              spacing: Responsive.gap(context, 8),
              runSpacing: Responsive.gap(context, 6),
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const KLabel(
                  text: 'Sort by',
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
                for (final option in HoldingSortField.values)
                  KChip(
                    label: option.label,
                    selected: option == field,
                    trailingIcon: option == field
                        ? (ascending
                              ? Icons.arrow_upward
                              : Icons.arrow_downward)
                        : null,
                    onTap: () => context.read<HoldingsCubit>().sortBy(option),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
