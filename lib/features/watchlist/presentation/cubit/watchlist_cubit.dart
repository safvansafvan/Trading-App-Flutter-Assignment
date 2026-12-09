import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/app_config/app_config.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/extension/string_ext.dart';
import 'package:trading_app_flutter_assignment/core/utils/model/response_model.dart';
import 'package:trading_app_flutter_assignment/core/utils/model/ui_message.dart';
import 'package:trading_app_flutter_assignment/core/utils/validation/validation.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/entities/watchlist.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/domain/repository/watchlist_repository.dart';
import 'package:trading_app_flutter_assignment/features/watchlist/presentation/cubit/watchlist_state.dart';

/// Owns every watchlist and which one is on screen.
///
/// Mutations are **optimistic**: the new state is emitted immediately (so a
/// drag-to-reorder never waits on disk) and then persisted. If persisting
/// fails the previous state is restored and an error message is raised, so
/// what is on screen never silently diverges from what is saved.
class WatchlistCubit extends Cubit<WatchlistState> {
  WatchlistCubit({
    required WatchlistRepository repository,
    String Function()? idGenerator,
  }) : _repository = repository,
       _newId = idGenerator ?? _defaultId,
       super(WatchlistState.initial());

  final WatchlistRepository _repository;
  final String Function() _newId;

  static String _defaultId() => 'wl_${DateTime.now().microsecondsSinceEpoch}';

  Future<void> load() async {
    emit(state.copyWith(status: StateStatus.loading));
    final result = await _repository.load();
    if (isClosed) return;
    if (result.isSuccess) {
      final lists = result.data ?? const <Watchlist>[];
      emit(
        state.copyWith(
          status: StateStatus.completed,
          watchlists: lists,
          selectedId: lists.firstOrNull?.id,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: StateStatus.errors,
          message: UiMessage.error(
            result.message ?? ResponseModel.genericErrorMessage,
          ),
        ),
      );
    }
  }

  void selectWatchlist(String id) {
    if (state.watchlists.any((w) => w.id == id)) {
      emit(state.copyWith(selectedId: id));
    }
  }

  Future<void> createWatchlist(String rawName) async {
    if (state.watchlists.length >= AppConfig.maxWatchlists) {
      emit(
        state.copyWith(
          message: UiMessage.error(
            'You can have at most ${AppConfig.maxWatchlists} watchlists.',
          ),
        ),
      );
      return;
    }
    final error = Validation.watchlistName(
      rawName,
      existingNames: state.watchlists.map((w) => w.name),
    );
    if (error != null) {
      emit(state.copyWith(message: UiMessage.error(error)));
      return;
    }
    final created = Watchlist(id: _newId(), name: rawName.normalizedSpaces());
    await _commit([...state.watchlists, created], selectedId: created.id);
  }

  Future<void> renameWatchlist(String id, String rawName) async {
    final error = Validation.watchlistName(
      rawName,
      existingNames: state.watchlists
          .where((w) => w.id != id)
          .map((w) => w.name),
    );
    if (error != null) {
      emit(state.copyWith(message: UiMessage.error(error)));
      return;
    }
    final name = rawName.normalizedSpaces();
    await _commit([
      for (final w in state.watchlists) w.id == id ? w.rename(name) : w,
    ]);
  }

  Future<void> deleteWatchlist(String id) async {
    final index = state.watchlists.indexWhere((w) => w.id == id);
    if (index < 0) return;
    final remaining = [...state.watchlists]..removeAt(index);

    // If the visible list was deleted, move to its neighbour.
    String? nextSelected = state.selectedId;
    if (state.selected?.id == id) {
      nextSelected = remaining.isEmpty
          ? null
          : remaining[index.clamp(0, remaining.length - 1)].id;
    }
    await _commit(remaining, selectedId: nextSelected);
  }

  Future<void> addSymbols(String watchlistId, Iterable<String> symbols) {
    return _update(watchlistId, (w) => w.withSymbolsAdded(symbols));
  }

  Future<void> removeSymbol(String watchlistId, String symbol) {
    return _update(watchlistId, (w) => w.withoutSymbol(symbol));
  }

  /// Undo for [removeSymbol]: puts the stock back at its old position.
  Future<void> restoreSymbol(String watchlistId, String symbol, int index) {
    return _update(watchlistId, (w) => w.withSymbolInsertedAt(symbol, index));
  }

  Future<void> reorder(String watchlistId, int oldIndex, int newIndex) {
    return _update(watchlistId, (w) => w.reordered(oldIndex, newIndex));
  }

  Future<void> _update(String id, Watchlist Function(Watchlist) change) {
    final current = state.watchlists.firstWhereOrNull((w) => w.id == id);
    if (current == null) return Future.value();
    final updated = change(current);
    if (updated == current) return Future.value();
    return _commit([
      for (final w in state.watchlists) w.id == id ? updated : w,
    ]);
  }

  Future<void> _commit(List<Watchlist> next, {String? selectedId}) async {
    final previous = state;
    emit(state.copyWith(watchlists: next, selectedId: selectedId));

    final result = await _repository.save(next);
    if (isClosed || result.isSuccess) return;

    emit(
      previous.copyWith(
        message: UiMessage.error(
          result.message ?? ResponseModel.genericErrorMessage,
        ),
      ),
    );
  }
}
