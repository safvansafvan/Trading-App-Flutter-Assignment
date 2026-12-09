import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/extension/string_ext.dart';

class Validation {
  Validation._();

  /// Validates a watchlist name. [existingNames] are the names already taken
  /// (exclude the list being renamed). Returns an error message or `null`.
  static String? watchlistName(
    String? value, {
    Iterable<String> existingNames = const [],
  }) {
    final name = value.normalizedSpaces();
    if (name.isEmpty) return 'Enter a name for the watchlist';
    if (name.length > AppConfig.maxWatchlistNameLength) {
      return 'Name can be at most ${AppConfig.maxWatchlistNameLength} characters';
    }
    final taken = existingNames.any(
      (existing) =>
          existing.normalizedSpaces().toLowerCase() == name.toLowerCase(),
    );
    if (taken) return 'A watchlist with this name already exists';
    return null;
  }
}
