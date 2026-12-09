import 'package:trading_app_flutter_assignment/core/utils/model/response_model.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/entities/watchlist.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/repository/watchlist_repository.dart';

class FakeWatchlistRepository implements WatchlistRepository {
  FakeWatchlistRepository(this.stored);

  List<Watchlist> stored;
  bool failSaves = false;
  int saveCount = 0;

  @override
  Future<ResponseModel<List<Watchlist>>> load() async =>
      ResponseModel.success(data: stored);

  @override
  Future<ResponseModel<void>> save(List<Watchlist> watchlists) async {
    saveCount++;
    if (failSaves) return ResponseModel.error(message: 'disk full');
    stored = watchlists;
    return ResponseModel.success();
  }
}
