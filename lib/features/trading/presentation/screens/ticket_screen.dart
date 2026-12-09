import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/di/dependency_injection.dart';
import 'package:trading_app_flutter_assignment/core/routes/routes.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_size.dart';
import 'package:trading_app_flutter_assignment/core/theme/responsive.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/repository/market_repository.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/repository/trading_repository.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/usecases/place_order.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/ticket_cubit.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/cubit/ticket_state.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/screens/order_confirmation_screen.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/widgets/order_summary_card.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/widgets/quantity_input.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/widgets/side_toggle.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/widgets/ticket_price_header.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/widgets/ticket_submit_bar.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_appbar/app_bar_title.dart';

/// Buy / Sell ticket for one stock, pre-filled with that stock and its live
/// price. Navigates to a confirmation once the order is filled.
class TicketScreen extends StatelessWidget {
  const TicketScreen({
    super.key,
    required this.symbol,
    this.side = OrderSide.buy,
  });

  final String symbol;
  final OrderSide side;

  /// Opens the ticket for [symbol] (used by watchlist, market and holdings).
  static Future<Object?>? open(
    String symbol, {
    OrderSide side = OrderSide.buy,
  }) {
    return AppNavigation.pushRouteWidget(
      TicketScreen(symbol: symbol, side: side),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TicketCubit(
        symbol: symbol,
        side: side,
        market: getIt<MarketRepository>(),
        trading: getIt<TradingRepository>(),
        placeOrder: getIt<PlaceOrder>(),
      ),
      child: BlocListener<TicketCubit, TicketState>(
        listenWhen: (previous, current) =>
            previous.placedOrder == null && current.placedOrder != null,
        listener: (context, state) => AppNavigation.pushRouteWidgetReplacement(
          OrderConfirmationScreen(order: state.placedOrder!),
        ),
        child: Scaffold(
          appBar: AppBar(
            title: BlocSelector<TicketCubit, TicketState, String>(
              selector: (state) => state.stockName,
              builder: (context, name) =>
                  KAppBarTitle(title: symbol, subtitle: name),
            ),
          ),
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusScope.of(context).unfocus(),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.all(
                      Responsive.padding(context, mobile: 16),
                    ),
                    children: [
                      const TicketPriceHeader(),
                      AppSize.spaceMedium,
                      const SideToggle(),
                      AppSize.spaceMedium,
                      const QuantityInput(),
                      AppSize.spaceMedium,
                      const OrderSummaryCard(),
                    ],
                  ),
                ),
                const TicketSubmitBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
