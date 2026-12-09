import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/holdings/domain/entities/portfolio.dart';
import 'package:trading_app_flutter_assignment/features/holdings/domain/usecases/build_portfolio.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/entities/quote.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/holding.dart';

const build = BuildPortfolio();

Holding holding(String symbol, int quantity, int investedPaise) =>
    Holding(symbol: symbol, quantity: quantity, invested: Money(investedPaise));

Map<String, Quote> quotes(Map<String, int> ltpPaise) => {
  for (final entry in ltpPaise.entries)
    entry.key: Quote(
      symbol: entry.key,
      ltp: Money(entry.value),
      previousClose: Money(entry.value),
    ),
};

List<String> symbolsOf(Portfolio portfolio) => [
  for (final p in portfolio.positions) p.symbol,
];

void main() {
  // ABC: 10 @ 100.00 -> now 110.00  (+100.00, +10.00 %)
  // DEF:  5 @ 200.00 -> now 190.00  ( -50.00,  -5.00 %)
  // GHI: 20 @  50.00 -> now  70.00  (+400.00, +40.00 %)
  final holdings = [
    holding('ABC', 10, 100000),
    holding('DEF', 5, 100000),
    holding('GHI', 20, 100000),
  ];
  final prices = quotes({'ABC': 11000, 'DEF': 19000, 'GHI': 7000});

  group('valuation', () {
    test('values every row at the live price', () {
      final portfolio = build(holdings: holdings, quotes: prices);
      final abc = portfolio.positions.firstWhere((p) => p.symbol == 'ABC');
      expect(abc.quantity, 10);
      expect(abc.averageCost, const Money(10000));
      expect(abc.ltp, const Money(11000));
      expect(abc.currentValue, const Money(110000));
      expect(abc.pnl, const Money(10000));
      expect(abc.pnlBps, 1000, reason: '+10.00 %');
    });

    test('a losing row has negative P&L and percentage', () {
      final portfolio = build(holdings: holdings, quotes: prices);
      final def = portfolio.positions.firstWhere((p) => p.symbol == 'DEF');
      expect(def.pnl, const Money(-5000));
      expect(def.pnlBps, -500, reason: '-5.00 %');
    });

    test('no holdings gives the empty portfolio', () {
      final portfolio = build(holdings: const [], quotes: prices);
      expect(portfolio, Portfolio.empty);
      expect(portfolio.summary.pnl, Money.zero);
      expect(portfolio.summary.pnlBps, 0, reason: 'no divide-by-zero');
    });

    test('a holding with no quote is valued at cost, not at zero', () {
      final portfolio = build(
        holdings: [holding('XYZ', 4, 40000)],
        quotes: const {},
      );
      final row = portfolio.positions.single;
      expect(row.ltp, const Money(10000));
      expect(row.pnl, Money.zero);
    });
  });

  group('summary', () {
    test('is the exact sum of the rows', () {
      final portfolio = build(holdings: holdings, quotes: prices);
      var invested = Money.zero;
      var value = Money.zero;
      var pnl = Money.zero;
      for (final row in portfolio.positions) {
        invested += row.invested;
        value += row.currentValue;
        pnl += row.pnl;
      }
      expect(portfolio.summary.invested, invested);
      expect(portfolio.summary.currentValue, value);
      expect(portfolio.summary.pnl, pnl);
      expect(portfolio.summary.invested, const Money(300000));
      expect(portfolio.summary.currentValue, const Money(345000));
      expect(portfolio.summary.pnl, const Money(45000));
      expect(portfolio.summary.pnlBps, 1500, reason: '+15.00 %');
    });

    test(
      'still equals the sum of the rows over many random-ish price sets',
      () {
        for (var seed = 1; seed <= 200; seed++) {
          final moved = quotes({
            'ABC': 9000 + (seed * 37) % 3000,
            'DEF': 17000 + (seed * 53) % 4000,
            'GHI': 6000 + (seed * 11) % 2000,
          });
          final portfolio = build(holdings: holdings, quotes: moved);
          final rowPnl = portfolio.positions.fold<Money>(
            Money.zero,
            (sum, row) => sum + row.pnl,
          );
          expect(portfolio.summary.pnl, rowPnl, reason: 'seed $seed');
          expect(
            portfolio.summary.currentValue - portfolio.summary.invested,
            rowPnl,
          );
        }
      },
    );
  });

  group('sorting', () {
    test('defaults to P&L, highest first', () {
      final portfolio = build(holdings: holdings, quotes: prices);
      expect(symbolsOf(portfolio), ['GHI', 'ABC', 'DEF']);
    });

    test('P&L ascending flips the order', () {
      final portfolio = build(
        holdings: holdings,
        quotes: prices,
        ascending: true,
      );
      expect(symbolsOf(portfolio), ['DEF', 'ABC', 'GHI']);
    });

    test('symbol sorts A to Z by default and Z to A when flipped', () {
      expect(
        symbolsOf(
          build(
            holdings: holdings,
            quotes: prices,
            sortField: HoldingSortField.symbol,
          ),
        ),
        ['ABC', 'DEF', 'GHI'],
      );
      expect(
        symbolsOf(
          build(
            holdings: holdings,
            quotes: prices,
            sortField: HoldingSortField.symbol,
            ascending: false,
          ),
        ),
        ['GHI', 'DEF', 'ABC'],
      );
    });

    test('current value sorts largest first by default', () {
      // values: ABC 1,100.00 · DEF 950.00 · GHI 1,400.00
      final portfolio = build(
        holdings: holdings,
        quotes: prices,
        sortField: HoldingSortField.currentValue,
      );
      expect(symbolsOf(portfolio), ['GHI', 'ABC', 'DEF']);
      expect(
        build(
          holdings: holdings,
          quotes: prices,
          sortField: HoldingSortField.currentValue,
          ascending: true,
        ).positions.map((p) => p.symbol),
        ['DEF', 'ABC', 'GHI'],
      );
    });

    test('equal keys fall back to symbol so rows never shuffle', () {
      final flat = build(
        holdings: [
          holding('ZED', 1, 10000),
          holding('ABC', 1, 10000),
          holding('MID', 1, 10000),
        ],
        quotes: quotes({'ZED': 10000, 'ABC': 10000, 'MID': 10000}),
      );
      expect(symbolsOf(flat), ['ABC', 'MID', 'ZED']);
    });

    test('re-ranks as prices move: a loser overtakes a winner', () {
      final before = build(holdings: holdings, quotes: prices);
      expect(symbolsOf(before).first, 'GHI');

      // GHI collapses below cost, DEF rallies.
      final after = build(
        holdings: holdings,
        quotes: quotes({'ABC': 11000, 'DEF': 25000, 'GHI': 3000}),
      );
      expect(symbolsOf(after), ['DEF', 'ABC', 'GHI']);
      expect(after.positions.last.pnl.isNegative, isTrue);
    });

    test('does not modify the holdings it is given', () {
      final input = List<Holding>.of(holdings);
      build(
        holdings: input,
        quotes: prices,
        sortField: HoldingSortField.symbol,
      );
      expect(input, holdings);
    });
  });

  group('exactness', () {
    test('average cost is for display only; invested stays exact', () {
      // 3 shares for 100.00 total: 33.333... average, rounded to 33.33.
      final h = holding('ABC', 3, 10000);
      expect(h.averageCost, const Money(3333));
      final portfolio = build(holdings: [h], quotes: quotes({'ABC': 3333}));
      // value 99.99, invested 100.00 -> exactly -0.01, not a rounding artefact
      expect(portfolio.summary.pnl, const Money(-1));
    });

    test('defaultAscending: only symbols start A to Z', () {
      expect(BuildPortfolio.defaultAscending(HoldingSortField.symbol), isTrue);
      expect(BuildPortfolio.defaultAscending(HoldingSortField.pnl), isFalse);
      expect(
        BuildPortfolio.defaultAscending(HoldingSortField.currentValue),
        isFalse,
      );
    });
  });
}
