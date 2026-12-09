import 'package:trading_app_flutter_assignment/core/utils/model/response_model.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/entities/watchlist.dart';

abstract class WatchlistRepository {
  /// Loads the saved watchlists. On the very first launch this seeds (and
  /// saves) a starter watchlist; afterwards it returns exactly what was
  /// saved, even if that is an empty list.
  Future<ResponseModel<List<Watchlist>>> load();

  /// Persists the complete set of watchlists, in order.
  Future<ResponseModel<void>> save(List<Watchlist> watchlists);
}
