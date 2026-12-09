import 'package:get_it/get_it.dart';
import 'package:trading_app_flutter_assignment/core/utils/local_storage/storage.dart';
import 'package:trading_app_flutter_assignment/features/market/data/datasource/mock_market_datasource.dart';
import 'package:trading_app_flutter_assignment/features/market/data/repository/market_repository_impl.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/repository/market_repository.dart';
import 'package:trading_app_flutter_assignment/features/trading/data/datasource/ledger_local_datasource.dart';
import 'package:trading_app_flutter_assignment/features/trading/data/repository/trading_repository_impl.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/repository/trading_repository.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/usecases/place_order.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/data/datasource/watchlist_local_datasource.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/data/repository/watchlist_repository_impl.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/repository/watchlist_repository.dart';

final GetIt getIt = GetIt.instance;

/// Registers every dependency. Order matters: storage must be initialised
/// before anything reads persisted state.
Future<void> setup() async {
  // Local storage first — repositories read persisted state on creation.
  final storage = LocalStorage();
  await storage.initStorage();
  getIt.registerSingleton<LocalStorage>(storage);

  // Market data: one feed engine, one repository, shared by the whole app.
  getIt.registerSingleton<MockMarketDataSource>(MockMarketDataSource());
  getIt.registerSingleton<MarketRepository>(
    MarketRepositoryImpl(datasource: getIt<MockMarketDataSource>()),
  );

  // Watchlists
  getIt.registerLazySingleton<WatchlistLocalDataSource>(
    () => WatchlistLocalDataSource(storage: getIt<LocalStorage>()),
  );
  getIt.registerLazySingleton<WatchlistRepository>(
    () =>
        WatchlistRepositoryImpl(datasource: getIt<WatchlistLocalDataSource>()),
  );

  // Trading: wallet, holdings and order history live in one ledger.
  getIt.registerLazySingleton<LedgerLocalDataSource>(
    () => LedgerLocalDataSource(storage: getIt<LocalStorage>()),
  );
  final trading = TradingRepositoryImpl(
    datasource: getIt<LedgerLocalDataSource>(),
  );
  await trading.load(); // restore wallet / holdings / orders before first frame
  getIt.registerSingleton<TradingRepository>(trading);
  getIt.registerLazySingleton<PlaceOrder>(
    () => PlaceOrder(
      market: getIt<MarketRepository>(),
      trading: getIt<TradingRepository>(),
    ),
  );
}
