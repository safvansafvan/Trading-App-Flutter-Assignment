import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/di/dependency_injection.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_size.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/repository/market_repository.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/feed_settings_cubit.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/feed_settings_state.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/feed_stats_cubit.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/widgets/feed_stats_panel.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/widgets/tick_rate_selector.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';
import 'package:trading_app_flutter_assignment/features/widgets/buttons/ac_button.dart';

/// Debug sheet for the mock feed: tick rate, pause/resume and live stats.
class FeedSettingsSheet extends StatelessWidget {
  const FeedSettingsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BlocProvider(
        create: (_) => FeedStatsCubit(repository: getIt<MarketRepository>()),
        child: const FeedSettingsSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          Responsive.padding(context, mobile: 16),
          0,
          Responsive.padding(context, mobile: 16),
          Responsive.paddingV(context, mobile: 16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const KLabel(
              text: 'Feed settings',
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
            AppSize.space4,
            const KLabel(
              text:
                  'Ticks per second, per stock. 20/s and 50/s are stress levels '
                  '(200 and 500 ticks/s across the 10 stocks).',
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
            AppSize.space16,
            const TickRateSelector(),
            AppSize.space16,
            const FeedStatsPanel(),
            AppSize.space8,
            const KLabel(
              text:
                  'Every tick updates the live book immediately; the UI is fed '
                  'one coalesced snapshot every 100 ms, so rebuilds stay '
                  'bounded no matter how fast the feed runs.',
              fontSize: 11,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
            AppSize.space16,
            BlocBuilder<FeedSettingsCubit, FeedSettingsState>(
              builder: (context, state) => KButton(
                text: state.isRunning ? 'Pause feed' : 'Resume feed',
                icon: state.isRunning ? Icons.pause : Icons.play_arrow,
                isOutlined: true,
                onTap: () => context.read<FeedSettingsCubit>().toggleRunning(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
