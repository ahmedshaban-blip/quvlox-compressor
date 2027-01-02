import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/cache_summary.dart';
import '../../domain/services/cache_storage_service.dart';

enum StorageActionStatus {
  idle,
  loadingCache,
  clearingCache,
  clearingHistory,
  done,
  error,
}

enum StorageFeedback {
  cacheCleared,
  cacheAlreadyEmpty,
  historyCleared,
  historyAlreadyEmpty,
  resetDone,
  error,
}

class StorageSettingsState extends Equatable {
  const StorageSettingsState({
    this.cacheBytes = 0,
    this.status = StorageActionStatus.idle,
    this.feedback,
    this.feedbackVersion = 0,
  });

  final int cacheBytes;
  final StorageActionStatus status;
  final StorageFeedback? feedback;
  final int feedbackVersion;

  StorageSettingsState copyWith({
    int? cacheBytes,
    StorageActionStatus? status,
    StorageFeedback? feedback,
    bool clearFeedback = false,
    int? feedbackVersion,
  }) {
    return StorageSettingsState(
      cacheBytes: cacheBytes ?? this.cacheBytes,
      status: status ?? this.status,
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
      feedbackVersion: feedbackVersion ?? this.feedbackVersion,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    cacheBytes,
    status,
    feedback,
    feedbackVersion,
  ];
}

/// Manages temporary cache measurement/cleanup and one-off feedback messages
/// for Settings storage actions.
class StorageSettingsCubit extends Cubit<StorageSettingsState> {
  StorageSettingsCubit(this._cacheService)
    : super(const StorageSettingsState());

  final CacheStorageService _cacheService;

  Future<void> loadCacheSize() async {
    if (isClosed) return;
    emit(state.copyWith(status: StorageActionStatus.loadingCache));
    try {
      final CacheSummary summary = await _cacheService.measure();
      if (isClosed) return;
      emit(
        state.copyWith(
          cacheBytes: summary.bytes,
          status: StorageActionStatus.idle,
        ),
      );
    } on Object {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: StorageActionStatus.error,
          feedback: StorageFeedback.error,
          feedbackVersion: state.feedbackVersion + 1,
        ),
      );
    }
  }

  Future<void> clearCache() async {
    if (isClosed) return;
    final int previous = state.cacheBytes;
    if (previous == 0) {
      emit(
        state.copyWith(
          status: StorageActionStatus.done,
          feedback: StorageFeedback.cacheAlreadyEmpty,
          feedbackVersion: state.feedbackVersion + 1,
        ),
      );
      return;
    }
    emit(state.copyWith(status: StorageActionStatus.clearingCache));
    try {
      final CacheSummary remaining = await _cacheService.clear();
      if (isClosed) return;
      emit(
        state.copyWith(
          cacheBytes: remaining.bytes,
          status: StorageActionStatus.done,
          feedback: StorageFeedback.cacheCleared,
          feedbackVersion: state.feedbackVersion + 1,
        ),
      );
    } on Object {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: StorageActionStatus.error,
          feedback: StorageFeedback.error,
          feedbackVersion: state.feedbackVersion + 1,
        ),
      );
    }
  }

  void notifyHistoryCleared({required bool wasEmpty}) {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: StorageActionStatus.done,
        feedback: wasEmpty
            ? StorageFeedback.historyAlreadyEmpty
            : StorageFeedback.historyCleared,
        feedbackVersion: state.feedbackVersion + 1,
      ),
    );
  }

  void notifyResetDone() {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: StorageActionStatus.done,
        feedback: StorageFeedback.resetDone,
        feedbackVersion: state.feedbackVersion + 1,
      ),
    );
  }
}
