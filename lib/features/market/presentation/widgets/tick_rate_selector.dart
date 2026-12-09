import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/feed_settings_cubit.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/feed_settings_state.dart';
import 'package:trading_app_flutter_assignment/features/widgets/states/k_chip.dart';

/// Chip row to choose the feed's tick rate (ticks per second per stock).
class TickRateSelector extends StatelessWidget {
  const TickRateSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<FeedSettingsCubit, FeedSettingsState, int>(
      selector: (state) => state.ticksPerSecondPerStock,
      builder: (context, selected) {
        return Wrap(
          spacing: Responsive.gap(context, 8),
          runSpacing: Responsive.gap(context, 8),
          children: [
            for (final rate in AppConfig.tickRateOptions)
              KChip(
                label: '$rate/s',
                selected: rate == selected,
                onTap: () =>
                    context.read<FeedSettingsCubit>().setTickRate(rate),
              ),
          ],
        );
      },
    );
  }
}
