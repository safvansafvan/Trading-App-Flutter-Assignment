import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app_flutter_assignment/core/di/dependency_injection.dart';
import 'package:trading_app_flutter_assignment/features/home/presentation/cubit/home_cubit.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/repository/market_repository.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/repository/trading_repository.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/usecases/place_order.dart';
import 'package:trading_app_flutter_assignment/features/trading/presentation/screens/ticket_screen.dart';
import 'package:trading_app_flutter_assignment/features/widgets/buttons/ac_button.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/trading_fixture.dart';

Finder get qtyField => find.byType(TextField);

/// The primary submit button; `onTap == null` means it is disabled.
KButton submitButton(WidgetTester tester) =>
    tester.widget<KButton>(find.byType(KButton));

void main() {
  late TestMarket market;
  late TradingFixture fx;

  /// Builds the market, account and DI container. Called from inside each
  /// test (not `setUp`) so every future it creates lives in the widget-test's
  /// fake-async zone and completes when the test pumps.
  Future<void> arrange() async {
    await getIt.reset();
    market = TestMarket(rate: 20);
    fx = await TradingFixture.boot();
    getIt
      ..registerSingleton<MarketRepository>(market.repository)
      ..registerSingleton<TradingRepository>(fx.repository)
      ..registerSingleton<PlaceOrder>(
        PlaceOrder(market: market.repository, trading: fx.repository),
      );
  }

  tearDown(() => getIt.reset());

  Future<void> openTicket(
    WidgetTester tester, {
    String symbol = 'RELIANCE',
  }) async {
    await arrange();
    await pumpApp(
      tester,
      market: market,
      providers: [BlocProvider<HomeCubit>(create: (_) => HomeCubit())],
      child: TicketScreen(symbol: symbol),
    );
  }

  testWidgets('opens pre-filled with the stock and its live LTP', (
    tester,
  ) async {
    await openTicket(tester, symbol: 'TCS');
    expect(find.text('TCS'), findsWidgets);
    expect(find.text('Tata Consultancy Services'), findsOneWidget);
    final ltp = market.repository.quoteOf('TCS')!.ltp.format();
    expect(find.text(ltp), findsWidgets);
    expect(find.text('Enter quantity'), findsWidgets);
  });

  testWidgets('LTP and projected order value update while the form is open', (
    tester,
  ) async {
    await openTicket(tester);
    await tester.enterText(qtyField, '10');
    await tester.pump();

    for (var i = 0; i < 5; i++) {
      await market.tick(tester, const Duration(seconds: 1));
      final ltp = market.repository.snapshot['RELIANCE']!.ltp;
      expect(find.text(ltp.format()), findsWidgets, reason: 'live LTP shown');
      expect(
        find.text(ltp.times(10).format()),
        findsWidgets,
        reason: 'order value = 10 x live LTP',
      );
    }
  });

  group('inline validation blocks submit', () {
    Future<void> expectBlocked(
      WidgetTester tester,
      String input,
      String message,
    ) async {
      await tester.enterText(qtyField, input);
      await tester.pump();
      expect(find.text(message), findsOneWidget, reason: 'input "$input"');
      expect(submitButton(tester).onTap, isNull, reason: 'submit disabled');
    }

    testWidgets('fractional quantity', (tester) async {
      await openTicket(tester);
      await expectBlocked(tester, '2.5', 'Quantity must be a whole number');
    });

    testWidgets('negative quantity', (tester) async {
      await openTicket(tester);
      await expectBlocked(tester, '-4', 'Quantity cannot be negative');
    });

    testWidgets('zero quantity', (tester) async {
      await openTicket(tester);
      await expectBlocked(tester, '0', 'Quantity must be at least 1');
    });

    testWidgets('order value above the available balance', (tester) async {
      await openTicket(tester);
      await tester.enterText(qtyField, '99999');
      await tester.pump();
      expect(find.textContaining('Insufficient balance'), findsOneWidget);
    });

    testWidgets('selling a stock that is not held', (tester) async {
      await openTicket(tester);
      await tester.tap(find.text('SELL'));
      await tester.pump();
      await tester.enterText(qtyField, '1');
      await tester.pump();
      expect(find.text("You don't hold any RELIANCE to sell."), findsOneWidget);
    });
  });

  testWidgets('a valid buy shows the confirmation and updates the wallet', (
    tester,
  ) async {
    await openTicket(tester);
    final before = fx.repository.ledger.balance;

    await tester.enterText(qtyField, '5');
    await tester.pump();
    await tester.tap(find.text('Buy RELIANCE'));
    await tester.pumpAndSettle();

    expect(find.text('Order executed'), findsOneWidget);
    final order = fx.repository.ledger.orders.single;
    expect(order.quantity, 5);
    expect(find.text(order.id), findsOneWidget);
    expect(find.text(order.value.format()), findsWidgets);
    expect(fx.repository.ledger.balance, before - order.value);
    expect(fx.repository.ledger.holdingOf('RELIANCE')!.quantity, 5);
    expect(find.text(fx.repository.ledger.balance.format()), findsOneWidget);
  });

  testWidgets('the max shortcut fills the largest affordable quantity', (
    tester,
  ) async {
    await openTicket(tester);
    final max =
        fx.repository.ledger.balance.paise ~/
        market.repository.quoteOf('RELIANCE')!.ltp.paise;
    await tester.tap(find.textContaining('Max '));
    await tester.pump();
    expect(tester.widget<TextField>(qtyField).controller!.text, '$max');
  });
}
