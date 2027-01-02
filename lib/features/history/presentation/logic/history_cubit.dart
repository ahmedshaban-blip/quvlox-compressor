import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/history_entry.dart';
import '../../domain/repositories/history_repository.dart';
import 'history_state.dart';

/// Loads the history and adds to it.
class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._repository) : super(const HistoryLoading());

  final HistoryRepository _repository;

  Future<void> load() async {
    emit(const HistoryLoading());
    try {
      final List<HistoryEntry> entries = await _repository.load();
      if (isClosed) return;
      emit(HistoryReady(entries));
    } catch (_) {
      if (isClosed) return;
      emit(const HistoryError());
    }
  }

  /// Records one finished compression, then refreshes what is shown.
  Future<void> record(HistoryEntry entry) async {
    try {
      await _repository.add(entry);
      if (isClosed) return;
      final List<HistoryEntry> entries = await _repository.load();
      if (isClosed) return;
      emit(HistoryReady(entries));
    } catch (_) {
      if (isClosed) return;
      emit(const HistoryError());
    }
  }

  Future<void> clear() async {
    try {
      await _repository.clear();
      if (isClosed) return;
      emit(const HistoryReady(<HistoryEntry>[]));
    } catch (_) {
      if (isClosed) return;
      emit(const HistoryError());
    }
  }
}
