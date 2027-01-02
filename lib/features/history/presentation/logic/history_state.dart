import '../../domain/entities/history_entry.dart';

/// What the history screen has to show.
sealed class HistoryState {
  const HistoryState();
}

class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

class HistoryError extends HistoryState {
  const HistoryError();
}

class HistoryReady extends HistoryState {
  const HistoryReady(this.entries);

  final List<HistoryEntry> entries;

  bool get isEmpty => entries.isEmpty;
}
