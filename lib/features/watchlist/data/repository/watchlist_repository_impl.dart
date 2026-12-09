import 'dart:developer';

import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/constants/app_data.dart';
import 'package:trading_app_flutter_assignment/core/utils/model/response_model.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/data/datasource/watchlist_local_datasource.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/data/models/watchlist_model.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/entities/watchlist.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/repository/watchlist_repository.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  WatchlistRepositoryImpl({required WatchlistLocalDataSource datasource})
    : _datasource = datasource;

  final WatchlistLocalDataSource _datasource;

  static final Set<String> _knownSymbols = {
    for (final seed in AppData.stockSeeds) seed.symbol,
  };

  @override
  Future<ResponseModel<List<Watchlist>>> load() async {
    try {
      final stored = _datasource.read();
      if (stored == null) {
        final seeded = [_starterWatchlist()];
        await _datasource.write(seeded.map(WatchlistModel.fromEntity).toList());
        return ResponseModel.success(data: seeded);
      }
      return ResponseModel.success(data: stored.map(_sanitize).toList());
    } catch (e, st) {
      // Corrupt or unreadable data must never brick the app: log it and start
      // from the starter list instead.
      log(
        'Failed to read watchlists, using defaults',
        error: e,
        stackTrace: st,
      );
      return ResponseModel.success(data: [_starterWatchlist()]);
    }
  }

  @override
  Future<ResponseModel<void>> save(List<Watchlist> watchlists) async {
    try {
      final ok = await _datasource.write(
        watchlists.map(WatchlistModel.fromEntity).toList(),
      );
      if (!ok) {
        return ResponseModel.error(message: 'Could not save your watchlists.');
      }
      return ResponseModel.success();
    } catch (e, st) {
      log('Failed to save watchlists', error: e, stackTrace: st);
      return ResponseModel.error(message: 'Could not save your watchlists.');
    }
  }

  Watchlist _starterWatchlist() => const Watchlist(
    id: 'default',
    name: AppConfig.defaultWatchlistName,
    symbols: AppConfig.defaultWatchlistSymbols,
  );

  /// Drops symbols that no longer exist in the stock universe, and duplicates,
  /// so stale persisted data can never put a ghost row on screen.
  Watchlist _sanitize(WatchlistModel model) {
    final seen = <String>{};
    final symbols = model.symbols
        .where((s) => _knownSymbols.contains(s) && seen.add(s))
        .toList();
    return Watchlist(id: model.id, name: model.name, symbols: symbols);
  }
}
