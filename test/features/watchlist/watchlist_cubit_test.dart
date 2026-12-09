import 'package:flutter_test/flutter_test.dart';
import '../../helpers/fake_watchlist_repository.dart';
import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/entities/watchlist.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/cubit/watchlist_cubit.dart';

void main() {
  late FakeWatchlistRepository repo;
  late WatchlistCubit cubit;
  var idCounter = 0;

  setUp(() async {
    idCounter = 0;
    repo = FakeWatchlistRepository(const [
      Watchlist(id: 'w1', name: 'Main', symbols: ['TCS', 'INFY', 'ITC']),
    ]);
    cubit = WatchlistCubit(
      repository: repo,
      idGenerator: () => 'new${++idCounter}',
    );
    await cubit.load();
  });

  tearDown(() => cubit.close());

  test('load selects the first watchlist', () {
    expect(cubit.state.status, StateStatus.completed);
    expect(cubit.state.selected?.id, 'w1');
  });

  group('create / rename / delete', () {
    test('create adds, selects and persists', () async {
      await cubit.createWatchlist('  Banks   & Finance ');
      expect(cubit.state.watchlists.map((w) => w.name), [
        'Main',
        'Banks & Finance',
      ]);
      expect(cubit.state.selected?.id, 'new1');
      expect(repo.stored, cubit.state.watchlists);
    });

    test(
      'rejects empty, duplicate (case-insensitive) and over-long names',
      () async {
        await cubit.createWatchlist('   ');
        expect(cubit.state.message?.isError, isTrue);
        await cubit.createWatchlist('main');
        expect(cubit.state.message?.text, contains('already exists'));
        await cubit.createWatchlist(
          'x' * (AppConfig.maxWatchlistNameLength + 1),
        );
        expect(cubit.state.watchlists, hasLength(1));
        expect(
          repo.saveCount,
          0,
          reason: 'invalid input must never be persisted',
        );
      },
    );

    test('enforces the maximum number of watchlists', () async {
      for (var i = 0; i < AppConfig.maxWatchlists - 1; i++) {
        await cubit.createWatchlist('List $i');
      }
      expect(cubit.state.watchlists, hasLength(AppConfig.maxWatchlists));
      await cubit.createWatchlist('One too many');
      expect(cubit.state.watchlists, hasLength(AppConfig.maxWatchlists));
      expect(cubit.state.message?.isError, isTrue);
    });

    test(
      'rename changes only the name; renaming to its own name is allowed',
      () async {
        await cubit.renameWatchlist('w1', 'Core');
        expect(cubit.state.selected?.name, 'Core');
        expect(cubit.state.selected?.symbols, ['TCS', 'INFY', 'ITC']);
        await cubit.renameWatchlist('w1', 'Core');
        expect(cubit.state.message?.isError, isNot(true));
      },
    );

    test('rename cannot take another watchlist\'s name', () async {
      await cubit.createWatchlist('Second');
      await cubit.renameWatchlist('w1', 'second');
      expect(cubit.state.watchlists.first.name, 'Main');
      expect(cubit.state.message?.isError, isTrue);
    });

    test('deleting the open watchlist selects its neighbour', () async {
      await cubit.createWatchlist('Second'); // selected = new1
      await cubit.deleteWatchlist('new1');
      expect(cubit.state.watchlists.map((w) => w.id), ['w1']);
      expect(cubit.state.selected?.id, 'w1');
    });

    test(
      'deleting the last watchlist leaves an empty (not re-seeded) state',
      () async {
        await cubit.deleteWatchlist('w1');
        expect(cubit.state.watchlists, isEmpty);
        expect(cubit.state.selected, isNull);
        expect(repo.stored, isEmpty);
      },
    );
  });

  group('stocks inside a watchlist', () {
    test('add ignores stocks already present', () async {
      await cubit.addSymbols('w1', ['TCS', 'SBIN']);
      expect(cubit.state.selected?.symbols, ['TCS', 'INFY', 'ITC', 'SBIN']);
      expect(repo.stored.single.symbols, ['TCS', 'INFY', 'ITC', 'SBIN']);
    });

    test('remove then undo restores the original position', () async {
      await cubit.removeSymbol('w1', 'INFY');
      expect(cubit.state.selected?.symbols, ['TCS', 'ITC']);
      expect(repo.stored.single.symbols, ['TCS', 'ITC']);
      await cubit.restoreSymbol('w1', 'INFY', 1);
      expect(cubit.state.selected?.symbols, ['TCS', 'INFY', 'ITC']);
    });

    test('reorder persists the new order', () async {
      await cubit.reorder('w1', 0, 3);
      expect(cubit.state.selected?.symbols, ['INFY', 'ITC', 'TCS']);
      expect(repo.stored.single.symbols, ['INFY', 'ITC', 'TCS']);
    });

    test('a no-op change does not hit the disk', () async {
      await cubit.reorder('w1', 1, 1);
      await cubit.addSymbols('w1', ['TCS']);
      await cubit.removeSymbol('w1', 'NOPE');
      expect(repo.saveCount, 0);
    });

    test('the same stock in two watchlists is independent per list', () async {
      await cubit.createWatchlist('Second');
      await cubit.addSymbols('new1', ['TCS']);
      await cubit.removeSymbol('w1', 'TCS');
      expect(cubit.state.watchlists[0].symbols, ['INFY', 'ITC']);
      expect(cubit.state.watchlists[1].symbols, ['TCS']);
    });
  });

  test('a failed save reverts the UI state and reports an error', () async {
    repo.failSaves = true;
    await cubit.removeSymbol('w1', 'TCS');
    expect(cubit.state.selected?.symbols, [
      'TCS',
      'INFY',
      'ITC',
    ], reason: 'reverted');
    expect(cubit.state.message?.isError, isTrue);
    expect(cubit.state.message?.text, 'disk full');
  });

  test('repeating the same error still produces a new message', () async {
    await cubit.createWatchlist('');
    final first = cubit.state.message;
    await cubit.createWatchlist('');
    expect(
      cubit.state.message,
      isNot(first),
      reason: 'listeners must fire each time',
    );
  });
}
