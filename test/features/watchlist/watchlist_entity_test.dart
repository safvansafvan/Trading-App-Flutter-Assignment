import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/entities/watchlist.dart';

void main() {
  const base = Watchlist(
    id: 'a',
    name: 'A',
    symbols: ['TCS', 'INFY', 'ITC', 'LT'],
  );

  group('reordered (ReorderableListView convention)', () {
    test('moving down uses newIndex - 1', () {
      // drag TCS (0) to just before ITC (index 2 in the list)
      expect(base.reordered(0, 2).symbols, ['INFY', 'TCS', 'ITC', 'LT']);
      // drag TCS to the very end
      expect(base.reordered(0, 4).symbols, ['INFY', 'ITC', 'LT', 'TCS']);
    });

    test('moving up', () {
      expect(base.reordered(3, 0).symbols, ['LT', 'TCS', 'INFY', 'ITC']);
    });

    test('dropping in place or out of range is a no-op', () {
      expect(base.reordered(1, 1), base);
      expect(base.reordered(1, 2), base);
      expect(base.reordered(9, 0), base);
      expect(base.reordered(-1, 0), base);
    });
  });

  test('withSymbolsAdded keeps order and ignores duplicates', () {
    final next = base.withSymbolsAdded(['SBIN', 'TCS', 'SBIN', 'AXISBANK']);
    expect(next.symbols, ['TCS', 'INFY', 'ITC', 'LT', 'SBIN', 'AXISBANK']);
  });

  test('withoutSymbol removes only that symbol', () {
    expect(base.withoutSymbol('INFY').symbols, ['TCS', 'ITC', 'LT']);
    expect(base.withoutSymbol('NOPE'), base);
  });

  test('withSymbolInsertedAt restores a removed symbol in place (undo)', () {
    final removed = base.withoutSymbol('INFY');
    expect(removed.withSymbolInsertedAt('INFY', 1), base);
    expect(removed.withSymbolInsertedAt('INFY', 99).symbols.last, 'INFY');
    expect(base.withSymbolInsertedAt('TCS', 2), base, reason: 'no duplicates');
  });

  test('rename keeps id and symbols', () {
    final renamed = base.rename('B');
    expect(renamed.id, 'a');
    expect(renamed.name, 'B');
    expect(renamed.symbols, base.symbols);
  });
}
