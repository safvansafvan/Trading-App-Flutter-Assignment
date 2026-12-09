import 'package:equatable/equatable.dart';

/// A named, ordered list of stock symbols. Order is the user's own order.
class Watchlist extends Equatable {
  const Watchlist({
    required this.id,
    required this.name,
    this.symbols = const [],
  });

  final String id;
  final String name;
  final List<String> symbols;

  bool contains(String symbol) => symbols.contains(symbol);

  Watchlist rename(String newName) =>
      Watchlist(id: id, name: newName, symbols: symbols);

  /// Appends [toAdd], skipping symbols already present (and duplicates within
  /// [toAdd] itself), keeping the existing order.
  Watchlist withSymbolsAdded(Iterable<String> toAdd) {
    final next = [...symbols];
    for (final symbol in toAdd) {
      if (!next.contains(symbol)) next.add(symbol);
    }
    return Watchlist(id: id, name: name, symbols: next);
  }

  Watchlist withoutSymbol(String symbol) => Watchlist(
    id: id,
    name: name,
    symbols: symbols.where((s) => s != symbol).toList(),
  );

  /// Inserts [symbol] at [index] (clamped), unless it is already present.
  Watchlist withSymbolInsertedAt(String symbol, int index) {
    if (symbols.contains(symbol)) return this;
    final next = [...symbols]..insert(index.clamp(0, symbols.length), symbol);
    return Watchlist(id: id, name: name, symbols: next);
  }

  /// Moves the item at [oldIndex] to [newIndex] using Flutter's
  /// `ReorderableListView` convention (where moving down needs `newIndex - 1`).
  Watchlist reordered(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= symbols.length) return this;
    var target = newIndex;
    if (target > oldIndex) target -= 1;
    target = target.clamp(0, symbols.length - 1);
    if (target == oldIndex) return this;
    final next = [...symbols];
    final moved = next.removeAt(oldIndex);
    next.insert(target, moved);
    return Watchlist(id: id, name: name, symbols: next);
  }

  @override
  List<Object?> get props => [id, name, symbols];
}
