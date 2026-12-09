import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/feed_stats_cubit.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/feed_stats_state.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

/// Shows measured throughput so the stress behaviour is verifiable on screen:
/// raw ticks per second vs. coalesced UI updates per second.
class FeedStatsPanel extends StatelessWidget {
  const FeedStatsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedStatsCubit, FeedStatsState>(
      builder: (context, stats) {
        return Container(
          padding: EdgeInsets.all(Responsive.padding(context, mobile: 14)),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(
              Responsive.cardRadius(context, mobile: 12),
            ),
            border: Border.all(color: AppColors.borderColor2),
          ),
          child: Row(
            children: [
              Expanded(
                child: _Metric(
                  label: 'Ticks generated',
                  value: '${stats.ticksPerSecond}/s',
                ),
              ),
              Expanded(
                child: _Metric(
                  label: 'UI updates',
                  value: '${stats.uiUpdatesPerSecond}/s',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KLabel(text: label, fontSize: 11, color: AppColors.textSecondary),
        SizedBox(height: Responsive.gap(context, 2)),
        KLabel(
          text: value,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          tabular: true,
        ),
      ],
    );
  }
}
