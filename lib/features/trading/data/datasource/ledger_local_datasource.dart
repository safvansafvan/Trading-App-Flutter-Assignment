import 'dart:convert';

import 'package:trading_app_flutter_assignment/core/constants/app_key.dart';
import 'package:trading_app_flutter_assignment/core/utils/local_storage/storage.dart';
import 'package:trading_app_flutter_assignment/features/trading/data/models/ledger_model.dart';

/// Stores the whole account under **one key**. A single write is the unit of
/// atomicity: wallet, holdings and orders can never be saved out of step with
/// each other (which separate keys would allow if the app died in between).
class LedgerLocalDataSource {
  LedgerLocalDataSource({required LocalStorage storage}) : _storage = storage;

  final LocalStorage _storage;

  /// `null` when nothing was ever saved. Throws if the stored data is corrupt.
  LedgerModel? read() {
    final raw = _storage.getString(AppKey.ledger);
    if (raw == null) return null;
    return LedgerModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<bool> write(LedgerModel model) =>
      _storage.setString(AppKey.ledger, jsonEncode(model.toJson()));
}
