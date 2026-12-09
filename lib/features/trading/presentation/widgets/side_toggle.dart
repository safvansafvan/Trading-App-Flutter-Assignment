import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/ticket_cubit.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/ticket_state.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

/// Buy / Sell segmented control. Each side is tinted with its own colour.
class SideToggle extends StatelessWidget {
  const SideToggle({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<TicketCubit, TicketState, OrderSide>(
      selector: (state) => state.side,
      builder: (context, selected) {
        return Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.fieldBg,
            borderRadius: BorderRadius.circular(
              Responsive.cardRadius(context, mobile: 12),
            ),
          ),
          child: Row(
            children: [
              for (final side in OrderSide.values)
                Expanded(
                  child: _SideOption(
                    side: side,
                    selected: side == selected,
                    onTap: () => context.read<TicketCubit>().sideChanged(side),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SideOption extends StatelessWidget {
  const _SideOption({
    required this.side,
    required this.selected,
    required this.onTap,
  });

  final OrderSide side;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(
      Responsive.cardRadius(context, mobile: 9),
    );
    return Material(
      color: selected ? AppColors.forSide(side) : Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: Responsive.paddingV(context, mobile: 11),
          ),
          child: Center(
            child: KLabel(
              text: side.label.toUpperCase(),
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
