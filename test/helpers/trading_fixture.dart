import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_app_flutter_assignment/core/utils/local_storage/storage.dart';
import 'package:trading_app_flutter_assignment/features/trading/data/datasource/ledger_local_datasource.dart';
import 'package:trading_app_flutter_assignment/features/trading/data/models/ledger_model.dart';
import 'package:trading_app_flutter_assignment/features/trading/data/repository/trading_repository_impl.dart';

/// Ledger data source whose writes can be made to fail on demand.
class FlakyLedgerDataSource extends LedgerLocalDataSource {
  FlakyLedgerDataSource({required super.storage});

  bool failWrites = false;
  int writes = 0;

  @override
  Future<bool> write(LedgerModel model) async {
    if (failWrites) return false;
    writes++;
    return super.write(model);
  }
}

/// A trading repository over (mock) shared preferences.
class TradingFixture {
  TradingFixture._(this.datasource, this.repository);

  final FlakyLedgerDataSource datasource;
  final TradingRepositoryImpl repository;

  /// Fresh install (or, with [initial], a device with existing data).
  static Future<TradingFixture> boot([
    Map<String, Object> initial = const {},
  ]) async {
    SharedPreferences.setMockInitialValues({...initial});
    return _create();
  }

  /// Models an app restart: new object graph, same disk.
  static Future<TradingFixture> restart() => _create();

  static Future<TradingFixture> _create() async {
    final storage = LocalStorage();
    await storage.initStorage();
    final datasource = FlakyLedgerDataSource(storage: storage);
    final repository = TradingRepositoryImpl(
      datasource: datasource,
      clock: () => DateTime(2026, 12, 9, 10, 30),
    );
    await repository.load();
    return TradingFixture._(datasource, repository);
  }
}
