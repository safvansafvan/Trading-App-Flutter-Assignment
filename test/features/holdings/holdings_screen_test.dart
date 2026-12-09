import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app_flutter_assignment/core/constants/app_data.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/extension/number_formate.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/cubit/holdings_cubit.dart';
import 'package:trading_app_flutter_assignment/features/holdings/presentation/screens/holdings_screen.dart';
import 'package:trading_app_flutter_assignment/features/home/presentation/cubit/home_cubit.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/trading_fixture.dart';

void main() {
  late TestMarket market;
  late TradingFixture fx;
  late HoldingsCubit cubit;
  late HomeCubit home;
  final tapped = <String>[];

  Future<void> trade(String symbol, OrderSide side, int quantity) async {
    final response = await fx.repository.placeOrder(
      symbol: symbol,
      side: side,
      quantity: quantity,
      price: market.repository.quoteOf(symbol)!.ltp,
    );
    expect(response.isSuccess, isTrue);
  }

  Future<void> buy(String symbol, int quantity) =>
      trade(symbol, OrderSide.buy, quantity);

  /// Built inside each test so its futures live in the test's fake-async zone.
  Future<void> open(WidgetTester tester, {List<String> held = const []}) async {
    tapped.clear();
    market = TestMarket(rate: 20);
    fx = await TradingFixture.boot();
    for (final symbol in held) {
      await buy(symbol, 3);
    }
    cubit = HoldingsCubit(trading: fx.repository, market: market.repository);
    home = HomeCubit()..select(HomeTab.holdings);
    addTearDown(cubit.close);
    addTearDown(home.close);

    await pumpApp(
      tester,
      market: market,
      providers: [
        BlocProvider<HoldingsCubit>.value(value: cubit),
        BlocProvider<HomeCubit>.value(value: home),
      ],
      child: HoldingsScreen(onStockTap: tapped.add),
    );
  }

  /// Vertical position of a row, to assert on display order.
  double rowTop(WidgetTester tester, String symbol) =>
      tester.getTopLeft(find.text(symbol)).dy;

  testWidgets('shows an empty state when nothing is held', (tester) async {
    await open(tester);
    expect(find.text('No holdings yet'), findsOneWidget);
    expect(find.text('Explore market'), findsOneWidget);
    expect(find.text('TOTAL P&L'), findsNothing);
  });

  testWidgets('the empty state sends you to the market', (tester) async {
    await open(tester);
    await tester.tap(find.text('Explore market'));
    await tester.pump();
    expect(home.state, HomeTab.market);
  });

  testWidgets('a row shows quantity, average cost, LTP, value and P&L', (
    tester,
  ) async {
    await open(tester, held: ['TCS']);
    final row = cubit.state.positionOf('TCS')!;

    expect(find.text('TCS'), findsOneWidget);
    expect(
      find.textContaining('3 × ${row.averageCost.format()} avg'),
      findsOne,
    );
    expect(find.text(row.ltp.format()), findsOneWidget);
    expect(find.text(row.currentValue.format()), findsWidgets);
    expect(find.text(row.pnl.format(signed: true)), findsWidgets);
    expect(
      find.text(NumberFormate.percentFromBps(row.pnlBps, signed: true)),
      findsWidgets,
    );
  });

  testWidgets('rows and the summary follow live prices', (tester) async {
    await open(tester, held: ['RELIANCE', 'INFY']);

    for (var i = 0; i < 6; i++) {
      await market.tick(tester, const Duration(seconds: 1));
      for (final symbol in ['RELIANCE', 'INFY']) {
        final ltp = market.repository.snapshot[symbol]!.ltp;
        expect(find.text(ltp.format()), findsOneWidget, reason: '$symbol LTP');
      }
      final summary = cubit.state.summary;
      expect(find.text(summary.currentValue.format()), findsWidgets);
      expect(find.text(summary.pnl.format(signed: true)), findsWidgets);
    }
  });

  testWidgets('the total on screen always equals the rows, all 10 held', (
    tester,
  ) async {
    await open(
      tester,
      held: [for (final seed in AppData.stockSeeds) seed.symbol],
    );
    expect(cubit.state.positions.length, 10);

    for (var i = 0; i < 10; i++) {
      await market.tick(tester, const Duration(milliseconds: 500));
      final state = cubit.state;
      final rowPnl = state.positions.fold(0, (sum, row) => sum + row.pnl.paise);
      final rowValue = state.positions.fold(
        0,
        (sum, row) => sum + row.currentValue.paise,
      );
      final rowInvested = state.positions.fold(
        0,
        (sum, row) => sum + row.invested.paise,
      );
      expect(state.summary.pnl.paise, rowPnl);
      expect(state.summary.currentValue.paise, rowValue);
      expect(state.summary.invested.paise, rowInvested);
      expect(
        find.text(state.summary.pnl.format(signed: true)),
        findsWidgets,
        reason: 'the headline total is what the cubit computed',
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('sorts by P&L descending by default', (tester) async {
    await open(tester, held: ['TCS', 'INFY', 'SBIN']);
    await market.tick(tester, const Duration(seconds: 3));

    final order = cubit.state.symbols;
    expect(order.length, 3);
    expect(rowTop(tester, order[0]), lessThan(rowTop(tester, order[1])));
    expect(rowTop(tester, order[1]), lessThan(rowTop(tester, order[2])));
  });

  testWidgets('tapping Symbol re-sorts A to Z, tapping again reverses', (
    tester,
  ) async {
    await open(tester, held: ['TCS', 'INFY', 'SBIN']);

    await tester.tap(find.text('Symbol'));
    await tester.pump();
    expect(rowTop(tester, 'INFY'), lessThan(rowTop(tester, 'SBIN')));
    expect(rowTop(tester, 'SBIN'), lessThan(rowTop(tester, 'TCS')));

    await tester.tap(find.text('Symbol'));
    await tester.pump();
    expect(rowTop(tester, 'TCS'), lessThan(rowTop(tester, 'SBIN')));
    expect(rowTop(tester, 'SBIN'), lessThan(rowTop(tester, 'INFY')));
  });

  testWidgets('tapping Value sorts by current value, largest first', (
    tester,
  ) async {
    await open(tester, held: ['TCS', 'ITC', 'LT']);
    await tester.tap(find.text('Value'));
    await tester.pump();

    final order = cubit.state.symbols;
    final values = [
      for (final row in cubit.state.positions) row.currentValue.paise,
    ];
    expect(values, [...values]..sort((a, b) => b.compareTo(a)));
    expect(rowTop(tester, order.first), lessThan(rowTop(tester, order.last)));
  });

  testWidgets('tapping a row reports its symbol', (tester) async {
    await open(tester, held: ['TCS', 'INFY']);
    await tester.tap(find.text('INFY'));
    await tester.pump();
    expect(tapped, ['INFY']);
  });

  testWidgets('a new holding appears and selling it all removes it', (
    tester,
  ) async {
    await open(tester, held: ['TCS']);
    expect(find.text('INFY'), findsNothing);

    await buy('INFY', 4);
    await tester.pump();
    await tester.pump();
    expect(find.text('INFY'), findsOneWidget);

    await trade('INFY', OrderSide.sell, 4);
    await tester.pump();
    await tester.pump();
    expect(find.text('INFY'), findsNothing);
    expect(find.text('TCS'), findsOneWidget);

    await trade('TCS', OrderSide.sell, 3);
    await tester.pump();
    await tester.pump();
    expect(find.text('No holdings yet'), findsOneWidget);
  });
}
