import '../entities/history_entry.dart';

/// What the app remembers about past compressions.
abstract interface class HistoryRepository {
  /// Newest first.
  Future<List<HistoryEntry>> load();

  Future<void> add(HistoryEntry entry);

  Future<void> clear();
}
