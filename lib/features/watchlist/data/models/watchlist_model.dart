import 'package:trading_app_flutter_assignment/features/watchlist/domain/entities/watchlist.dart';

/// JSON representation of a [Watchlist] as stored on disk.
class WatchlistModel {
  const WatchlistModel({
    required this.id,
    required this.name,
    required this.symbols,
  });

  factory WatchlistModel.fromEntity(Watchlist watchlist) => WatchlistModel(
    id: watchlist.id,
    name: watchlist.name,
    symbols: watchlist.symbols,
  );

  factory WatchlistModel.fromJson(Map<String, dynamic> json) => WatchlistModel(
    id: json['id'] as String,
    name: json['name'] as String,
    symbols: (json['symbols'] as List<dynamic>).cast<String>(),
  );

  final String id;
  final String name;
  final List<String> symbols;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'symbols': symbols};

  Watchlist toEntity() => Watchlist(id: id, name: name, symbols: symbols);
}
