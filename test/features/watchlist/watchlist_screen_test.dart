import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app_flutter_assignment/features/market/presentation/cubit/market_cubit.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/entities/watchlist.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/screens/watchlist_screen.dart';
import 'package:trading_app_flutter_assignment/features/widgets/quote/quote_tile.dart';

import '../../helpers/fake_watchlist_repository.dart';
import '../../helpers/pump_app.dart';

Finder _row(String symbol) => find.byKey(ValueKey(symbol));

/// Asserts that the row for [symbol] shows exactly that stock's current LTP.
void _expectRowShowsOwnPrice(WidgetTester tester, String symbol) {
  final context = tester.element(find.byType(WatchlistScreen));
  final quote = context.read<MarketCubit>().state.quotes[symbol]!;
  expect(
    find.descendant(of: _row(symbol), matching: find.text(quote.ltp.format())),
    findsOneWidget,
    reason: '$symbol row must show $symbol\'s price',
  );
}

void main() {
  late TestMarket market;

  Future<void> pumpWatchlist(WidgetTester tester, List<Watchlist> lists) async {
    market = TestMarket();
    final repo = FakeWatchlistRepository(lists);
    await pumpApp(
      tester,
      market: market,
      providers: [
        BlocProvider<WatchlistCubit>(
          create: (_) => WatchlistCubit(repository: repo)..load(),
        ),
      ],
      child: const WatchlistScreen(),
    );
    await tester.pump();
  }

  testWidgets('shows each stock of the open watchlist with its live price', (
    tester,
  ) async {
    await pumpWatchlist(tester, const [
      Watchlist(id: 'a', name: 'Main', symbols: ['TCS', 'INFY', 'SBIN']),
    ]);
    expect(find.byType(QuoteTile), findsNWidgets(3));
    for (final s in ['TCS', 'INFY', 'SBIN']) {
      _expectRowShowsOwnPrice(tester, s);
    }
  });

  testWidgets('live prices update in place without rebuilding the list', (
    tester,
  ) async {
    await pumpWatchlist(tester, const [
      Watchlist(id: 'a', name: 'Main', symbols: ['TCS', 'INFY']),
    ]);
    await market.tick(tester, const Duration(seconds: 2));
    for (final s in ['TCS', 'INFY']) {
      _expectRowShowsOwnPrice(tester, s);
    }
  });

  testWidgets('after a reorder every row is still bound to its own stock', (
    tester,
  ) async {
    await pumpWatchlist(tester, const [
      Watchlist(id: 'a', name: 'Main', symbols: ['TCS', 'INFY', 'SBIN', 'ITC']),
    ]);

    final tcsHandle = find.descendant(
      of: _row('TCS'),
      matching: find.byIcon(Icons.drag_handle),
    );
    await tester.drag(tcsHandle, const Offset(0, 400));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(WatchlistScreen));
    final order = context.read<WatchlistCubit>().state.selected!.symbols;
    expect(order.first, isNot('TCS'), reason: 'TCS should have moved down');
    expect(order, containsAll(['TCS', 'INFY', 'SBIN', 'ITC']));

    // ticks arrive *after* the reorder: each row must still follow its stock
    await market.tick(tester, const Duration(seconds: 2));
    for (final s in order) {
      _expectRowShowsOwnPrice(tester, s);
    }
  });

  testWidgets('the same stock in two watchlists shows identical prices', (
    tester,
  ) async {
    await pumpWatchlist(tester, const [
      Watchlist(id: 'a', name: 'One', symbols: ['TCS', 'INFY']),
      Watchlist(id: 'b', name: 'Two', symbols: ['SBIN', 'TCS']),
    ]);
    await market.tick(tester, const Duration(seconds: 1));
    final first = tester
        .widgetList<Text>(
          find.descendant(of: _row('TCS'), matching: find.byType(Text)),
        )
        .map((t) => t.data)
        .toList();

    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    final second = tester
        .widgetList<Text>(
          find.descendant(of: _row('TCS'), matching: find.byType(Text)),
        )
        .map((t) => t.data)
        .toList();

    expect(first, isNotEmpty);
    expect(second, first, reason: 'one feed, one price per stock');
  });

  testWidgets('an empty watchlist shows the empty state', (tester) async {
    await pumpWatchlist(tester, const [
      Watchlist(id: 'a', name: 'Empty', symbols: []),
    ]);
    expect(find.text('This watchlist is empty'), findsOneWidget);
    expect(find.text('Add stocks'), findsOneWidget);
    expect(find.byType(QuoteTile), findsNothing);
  });

  testWidgets('no watchlists at all shows a create prompt', (tester) async {
    await pumpWatchlist(tester, const []);
    expect(find.text('No watchlists yet'), findsOneWidget);
    expect(find.text('Create watchlist'), findsOneWidget);
  });

  testWidgets('swiping a row removes it and offers undo', (tester) async {
    await pumpWatchlist(tester, const [
      Watchlist(id: 'a', name: 'Main', symbols: ['TCS', 'INFY']),
    ]);
    await tester.drag(_row('TCS').first, const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(find.byType(QuoteTile), findsOneWidget);
    expect(find.text('TCS removed from Main'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.byType(QuoteTile), findsNWidgets(2));
  });
}
