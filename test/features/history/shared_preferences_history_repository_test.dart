import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/history/data/shared_preferences_history_repository.dart';
import 'package:quvlox_compressor/features/history/domain/entities/history_entry.dart';
import 'package:quvlox_compressor/features/history/presentation/logic/history_cubit.dart';
import 'package:quvlox_compressor/features/history/presentation/logic/history_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The real repository against the plugin's test double: what is written must
/// come back, newest first, on the next launch.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  HistoryEntry entry(String name, {int original = 1000, int result = 400}) =>
      HistoryEntry(
        fileName: name,
        originalBytes: original,
        resultBytes: result,
        width: 800,
        height: 600,
        createdAt: DateTime.utc(2026, 12, 31, 10),
      );

  test('a fresh install has no history', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferencesHistoryRepository repository =
        SharedPreferencesHistoryRepository(
          await SharedPreferences.getInstance(),
        );
    expect(await repository.load(), isEmpty);
  });

  test('entries come back newest first, after a restart', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferencesHistoryRepository repository =
        SharedPreferencesHistoryRepository(
          await SharedPreferences.getInstance(),
        );
    await repository.add(entry('one.png'));
    await repository.add(entry('two.png'));

    final SharedPreferencesHistoryRepository afterRestart =
        SharedPreferencesHistoryRepository(
          await SharedPreferences.getInstance(),
        );
    final List<HistoryEntry> loaded = await afterRestart.load();

    expect(loaded.map((HistoryEntry e) => e.fileName), <String>[
      'two.png',
      'one.png',
    ]);
    expect(loaded.first.savedFraction, 0.6);
  });

  test('the list is capped so it cannot grow without end', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferencesHistoryRepository repository =
        SharedPreferencesHistoryRepository(
          await SharedPreferences.getInstance(),
        );
    for (
      int i = 0;
      i < SharedPreferencesHistoryRepository.maxEntries + 5;
      i++
    ) {
      await repository.add(entry('file-$i.png'));
    }

    final List<HistoryEntry> loaded = await repository.load();
    expect(loaded.length, SharedPreferencesHistoryRepository.maxEntries);
    expect(loaded.first.fileName, 'file-104.png');
  });

  test('clear empties it, and the cubit shows the empty state', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferencesHistoryRepository repository =
        SharedPreferencesHistoryRepository(
          await SharedPreferences.getInstance(),
        );
    await repository.add(entry('one.png'));

    final HistoryCubit cubit = HistoryCubit(repository);
    await cubit.load();
    await cubit.clear();

    expect(await repository.load(), isEmpty);
    final HistoryReady ready = cubit.state as HistoryReady;
    expect(ready.isEmpty, isTrue);
  });
}
