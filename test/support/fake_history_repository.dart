import 'package:quvlox_compressor/features/history/domain/entities/history_entry.dart';
import 'package:quvlox_compressor/features/history/domain/repositories/history_repository.dart';

/// History kept in memory for the length of one test.
class FakeHistoryRepository implements HistoryRepository {
  FakeHistoryRepository([List<HistoryEntry>? initial])
    : entries = <HistoryEntry>[...?initial];

  final List<HistoryEntry> entries;

  @override
  Future<List<HistoryEntry>> load() async => <HistoryEntry>[...entries];

  @override
  Future<void> add(HistoryEntry entry) async => entries.insert(0, entry);

  @override
  Future<void> clear() async => entries.clear();
}
