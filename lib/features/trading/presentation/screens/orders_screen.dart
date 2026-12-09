import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/di/dependency_injection.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/repository/trading_repository.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/orders_cubit.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/orders_state.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/widgets/order_tile.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/widgets/wallet_card.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_appbar/app_bar_title.dart';
import 'package:trading_app_flutter_assignment/features/widgets/app_toast.dart';
import 'package:trading_app_flutter_assignment/features/widgets/dialogs/confirm_dialog.dart';
import 'package:trading_app_flutter_assignment/features/widgets/states/empty_state.dart';

/// Wallet balance and the history of every executed order.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    final cubit = context.read<OrdersCubit>();
    final confirmed = await KConfirmDialog.show(
      context,
      title: 'Reset account?',
      message:
          'This clears all holdings and orders and restores the wallet to '
          '${AppConfig.startingBalance.format()}.',
      confirmLabel: 'Reset',
      destructive: true,
    );
    if (confirmed) await cubit.resetAccount();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrdersCubit(repository: getIt<TradingRepository>()),
      child: BlocListener<OrdersCubit, OrdersState>(
        listenWhen: (previous, current) =>
            current.message != null && previous.message != current.message,
        listener: (context, state) {
          final message = state.message!;
          message.isError
              ? AppToast.error(message.text)
              : AppToast.show(message: message.text);
        },
        child: Builder(
          builder: (context) => Scaffold(
            appBar: AppBar(
              title: const KAppBarTitle(
                title: 'Orders',
                subtitle: 'Wallet and order history',
              ),
              actions: [
                PopupMenuButton<void>(
                  tooltip: 'More',
                  icon: const Icon(Icons.more_vert),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      onTap: () => _confirmReset(context),
                      child: const Text('Reset account'),
                    ),
                  ],
                ),
              ],
            ),
            body: Column(
              children: [
                const WalletCard(),
                Expanded(
                  child: BlocSelector<OrdersCubit, OrdersState, List<Order>>(
                    selector: (state) => state.orders,
                    builder: (context, orders) {
                      if (orders.isEmpty) {
                        return const KEmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'No orders yet',
                          subtitle:
                              'Tap a stock in Market or Watchlist to place your first order.',
                        );
                      }
                      return ListView.separated(
                        itemCount: orders.length,
                        separatorBuilder: (_, _) => const Divider(),
                        itemBuilder: (context, index) => OrderTile(
                          key: ValueKey(orders[index].id),
                          order: orders[index],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
