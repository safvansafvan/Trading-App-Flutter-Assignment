import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/constants/app_key.dart';
import 'package:trading_app_flutter_assignment/core/utils/local_storage/storage.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/data/datasource/watchlist_local_datasource.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/data/repository/watchlist_repository_impl.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/entities/watchlist.dart';

/// Builds a repository over the (mock) shared preferences. Calling it again
/// models an app restart: a brand new object graph reading the same disk.
Future<WatchlistRepositoryImpl> boot([
  Map<String, Object> initial = const {},
]) async {
  SharedPreferences.setMockInitialValues({...initial});
  final storage = LocalStorage();
  await storage.initStorage();
  return WatchlistRepositoryImpl(
    datasource: WatchlistLocalDataSource(storage: storage),
  );
}

Future<WatchlistRepositoryImpl> restart() async {
  final storage = LocalStorage();
  await storage.initStorage();
  return WatchlistRepositoryImpl(
    datasource: WatchlistLocalDataSource(storage: storage),
  );
}

void main() {
  test('first launch seeds a starter watchlist', () async {
    final repo = await boot();
    final result = await repo.load();
    expect(result.isSuccess, isTrue);
    expect(result.data, hasLength(1));
    expect(result.data!.single.name, AppConfig.defaultWatchlistName);
    expect(result.data!.single.symbols, AppConfig.defaultWatchlistSymbols);
  });

  test(
    'saved watchlists and their order are restored after a restart',
    () async {
      final repo = await boot();
      await repo.load();
      const saved = [
        Watchlist(
          id: '1',
          name: 'Banks',
          symbols: ['SBIN', 'HDFCBANK', 'AXISBANK'],
        ),
        Watchlist(id: '2', name: 'Empty', symbols: []),
      ];
      expect((await repo.save(saved)).isSuccess, isTrue);

      final afterRestart = await restart();
      final loaded = (await afterRestart.load()).data!;
      expect(loaded, saved);
      expect(loaded.first.symbols, [
        'SBIN',
        'HDFCBANK',
        'AXISBANK',
      ], reason: 'order kept');
    },
  );

  test('deleting every watchlist stays deleted (not re-seeded)', () async {
    final repo = await boot();
    await repo.load();
    await repo.save(const []);
    final loaded = (await (await restart()).load()).data!;
    expect(loaded, isEmpty);
  });

  test(
    'corrupt stored data falls back to the starter list instead of crashing',
    () async {
      final repo = await boot({AppKey.watchlists: '{not valid json'});
      final result = await repo.load();
      expect(result.isSuccess, isTrue);
      expect(result.data!.single.name, AppConfig.defaultWatchlistName);
    },
  );

  test('unknown symbols and duplicates in stored data are dropped', () async {
    final repo = await boot({
      AppKey.watchlists:
          '[{"id":"x","name":"Old","symbols":["TCS","GONE","TCS","INFY"]}]',
    });
    final loaded = (await repo.load()).data!;
    expect(loaded.single.symbols, ['TCS', 'INFY']);
  });
}
