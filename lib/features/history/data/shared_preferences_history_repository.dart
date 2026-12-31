import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/history_entry.dart';
import '../domain/repositories/history_repository.dart';

/// History as a small JSON list in the platform's key-value store.
///
/// Capped at [maxEntries], because this is a record of recent work, not an
/// archive: the files themselves live where the user saved them.
class SharedPreferencesHistoryRepository implements HistoryRepository {
  SharedPreferencesHistoryRepository(this._prefs);

  static const String _key = 'history.entries';
  static const int maxEntries = 100;

  final SharedPreferences _prefs;

  @override
  Future<List<HistoryEntry>> load() async {
    final String? raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return <HistoryEntry>[];
    final Object? decoded = jsonDecode(raw);
    if (decoded is! List) return <HistoryEntry>[];
    return <HistoryEntry>[
      for (final Object? item in decoded)
        if (item is Map<String, Object?>)
          if (HistoryEntry.fromJson(item) case final HistoryEntry entry) entry,
    ];
  }

  @override
  Future<void> add(HistoryEntry entry) async {
    final List<HistoryEntry> entries = <HistoryEntry>[entry, ...await load()];
    final List<HistoryEntry> capped = entries.length > maxEntries
        ? entries.sublist(0, maxEntries)
        : entries;
    await _prefs.setString(
      _key,
      jsonEncode(<Map<String, Object?>>[
        for (final HistoryEntry item in capped) item.toJson(),
      ]),
    );
  }

  @override
  Future<void> clear() => _prefs.remove(_key);
}
