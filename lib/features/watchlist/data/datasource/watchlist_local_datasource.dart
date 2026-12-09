import 'dart:convert';

import 'package:trading_app_flutter_assignment/core/constants/app_key.dart';
import 'package:trading_app_flutter_assignment/core/utils/local_storage/storage.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/data/models/watchlist_model.dart';

class WatchlistLocalDataSource {
  WatchlistLocalDataSource({required LocalStorage storage})
    : _storage = storage;

  final LocalStorage _storage;

  /// `null` when nothing was ever saved (first launch). Throws a
  /// [FormatException] / [TypeError] if the stored data is corrupt.
  List<WatchlistModel>? read() {
    final raw = _storage.getString(AppKey.watchlists);
    if (raw == null) return null;
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => WatchlistModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<bool> write(List<WatchlistModel> watchlists) => _storage.setString(
    AppKey.watchlists,
    jsonEncode(watchlists.map((w) => w.toJson()).toList()),
  );
}
