import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StockPickerState extends Equatable {
  const StockPickerState({this.selected = const {}});

  /// Symbols ticked in the picker (not yet in the watchlist).
  final Set<String> selected;

  int get count => selected.length;

  @override
  List<Object?> get props => [selected];
}

/// Tracks which stocks are ticked while the picker is open.
class StockPickerCubit extends Cubit<StockPickerState> {
  StockPickerCubit() : super(const StockPickerState());

  void toggle(String symbol) {
    final next = {...state.selected};
    if (!next.remove(symbol)) next.add(symbol);
    emit(StockPickerState(selected: next));
  }
}
