import 'package:equatable/equatable.dart';

/// Export status for a single completed batch item.
enum BatchItemExportStatus {
  idle,
  saving,
  saved,
  permissionDenied,
  failed,
  cancelled,
}

/// Tracks both per-item save/share outcomes and batch "Save all" progress.
class BatchExportState extends Equatable {
  const BatchExportState({
    this.itemStatuses = const <int, BatchItemExportStatus>{},
    this.isSavingAll = false,
    this.saveAllCurrent = 0,
    this.saveAllTotal = 0,
    this.savedCount = 0,
    this.failedCount = 0,
    this.skippedCount = 0,
    this.permissionDenied = false,
    this.lastShareFailed = false,
    this.hasCompletedSaveAll = false,
  });

  final Map<int, BatchItemExportStatus> itemStatuses;
  final bool isSavingAll;
  final int saveAllCurrent;
  final int saveAllTotal;
  final int savedCount;
  final int failedCount;
  final int skippedCount;
  final bool permissionDenied;
  final bool lastShareFailed;
  final bool hasCompletedSaveAll;

  BatchItemExportStatus statusFor(int index) =>
      itemStatuses[index] ?? BatchItemExportStatus.idle;

  bool get hasAnyWorking =>
      isSavingAll ||
      itemStatuses.values.any(
        (BatchItemExportStatus s) => s == BatchItemExportStatus.saving,
      );

  BatchExportState copyWith({
    Map<int, BatchItemExportStatus>? itemStatuses,
    bool? isSavingAll,
    int? saveAllCurrent,
    int? saveAllTotal,
    int? savedCount,
    int? failedCount,
    int? skippedCount,
    bool? permissionDenied,
    bool? lastShareFailed,
    bool? hasCompletedSaveAll,
  }) {
    return BatchExportState(
      itemStatuses: itemStatuses ?? this.itemStatuses,
      isSavingAll: isSavingAll ?? this.isSavingAll,
      saveAllCurrent: saveAllCurrent ?? this.saveAllCurrent,
      saveAllTotal: saveAllTotal ?? this.saveAllTotal,
      savedCount: savedCount ?? this.savedCount,
      failedCount: failedCount ?? this.failedCount,
      skippedCount: skippedCount ?? this.skippedCount,
      permissionDenied: permissionDenied ?? this.permissionDenied,
      lastShareFailed: lastShareFailed ?? this.lastShareFailed,
      hasCompletedSaveAll: hasCompletedSaveAll ?? this.hasCompletedSaveAll,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    itemStatuses,
    isSavingAll,
    saveAllCurrent,
    saveAllTotal,
    savedCount,
    failedCount,
    skippedCount,
    permissionDenied,
    lastShareFailed,
    hasCompletedSaveAll,
  ];
}
