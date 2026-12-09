import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/constants/app_data.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/feed_settings_cubit.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/feed_settings_state.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/market_cubit.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

/// "● LIVE · 5 ticks/s per stock · 50 total" strip under the app bar.
class LiveStatusBar extends StatelessWidget {
  const LiveStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final stockCount = context.read<MarketCubit>().state.stocks.length;
    return BlocBuilder<FeedSettingsCubit, FeedSettingsState>(
      builder: (context, state) {
        final color = state.isRunning ? AppColors.gain : AppColors.warning;
        final total = state.ticksPerSecondPerStock * stockCount;
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Responsive.padding(context, mobile: 16),
            vertical: Responsive.paddingV(context, mobile: 8),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              SizedBox(width: Responsive.gap(context, 6)),
              KLabel(
                text: state.isRunning ? 'LIVE' : 'PAUSED',
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: color,
                letterSpacing: 0.6,
              ),
              SizedBox(width: Responsive.gap(context, 6)),
              KLabel(
                text:
                    '$dot ${state.ticksPerSecondPerStock} ticks/s per stock '
                    '$dot $total total',
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        );
      },
    );
  }
}
