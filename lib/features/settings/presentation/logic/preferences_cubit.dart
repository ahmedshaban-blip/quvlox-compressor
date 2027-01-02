import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/preferences/default_compression_preferences.dart';
import '../../../../core/preferences/filename_suffix_sanitizer.dart';
import '../../domain/repositories/settings_store.dart';

/// Holds global default compression preferences (image, video, batch, and
/// output filename suffix), persisted strictly on-device.
class PreferencesCubit extends Cubit<CompressionDefaults> {
  PreferencesCubit(this._store) : super(_store.readCompressionDefaults());

  final SettingsStore _store;

  Future<void> updateImageDefaults(DefaultImagePreferences image) async {
    if (isClosed) return;
    emit(state.copyWith(image: image));
    await _store.writeImageDefaults(image);
  }

  Future<void> updateVideoDefaults(DefaultVideoPreferences video) async {
    if (isClosed) return;
    emit(state.copyWith(video: video));
    await _store.writeVideoDefaults(video);
  }

  Future<void> updateBatchDefaults(DefaultBatchPreferences batch) async {
    if (isClosed) return;
    emit(state.copyWith(batch: batch));
    await _store.writeBatchDefaults(batch);
  }

  /// Validates and persists [rawSuffix]. Returns `true` if accepted.
  Future<bool> updateFilenameSuffix(String rawSuffix) async {
    final String? valid = FilenameSuffixSanitizer.validate(rawSuffix);
    if (valid == null || isClosed) return false;
    emit(state.copyWith(filenameSuffix: valid));
    await _store.writeFilenameSuffix(valid);
    return true;
  }

  /// Clears all persisted preference keys and emits factory defaults.
  Future<void> resetAll() async {
    await _store.resetAll();
    if (isClosed) return;
    emit(const CompressionDefaults());
  }
}
