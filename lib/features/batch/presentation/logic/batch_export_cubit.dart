import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../image_compress/domain/entities/compressed_image.dart';
import '../../../result/domain/services/result_exporter.dart';
import '../../domain/entities/batch_item.dart';
import 'batch_export_state.dart';

/// Saves all completed batch items sequentially, or saves/shares one item.
class BatchExportCubit extends Cubit<BatchExportState> {
  BatchExportCubit(this._exporter) : super(const BatchExportState());

  final ResultExporter _exporter;

  Future<void> saveAll(List<BatchItem> items) async {
    if (isClosed || state.isSavingAll) return;

    final List<int> targets = <int>[];
    int skipped = 0;
    for (int i = 0; i < items.length; i++) {
      final BatchItem item = items[i];
      if (item.status != BatchItemStatus.done || item.result == null) continue;
      if (state.statusFor(i) == BatchItemExportStatus.saved) {
        skipped++;
        continue;
      }
      targets.add(i);
    }

    if (targets.isEmpty) {
      emit(
        state.copyWith(
          isSavingAll: false,
          saveAllCurrent: 0,
          saveAllTotal: 0,
          savedCount: 0,
          failedCount: 0,
          skippedCount: skipped,
          permissionDenied: false,
          lastShareFailed: false,
          hasCompletedSaveAll: true,
        ),
      );
      return;
    }

    int saved = 0;
    int failed = 0;
    bool denied = false;
    Map<int, BatchItemExportStatus> statuses =
        Map<int, BatchItemExportStatus>.from(state.itemStatuses);

    emit(
      state.copyWith(
        isSavingAll: true,
        saveAllCurrent: 0,
        saveAllTotal: targets.length,
        savedCount: 0,
        failedCount: 0,
        skippedCount: skipped,
        permissionDenied: false,
        lastShareFailed: false,
        hasCompletedSaveAll: false,
      ),
    );

    for (int step = 0; step < targets.length; step++) {
      if (isClosed) return;
      final int index = targets[step];
      final BatchItem item = items[index];
      final CompressedImage result = item.result!;

      statuses = <int, BatchItemExportStatus>{
        ...statuses,
        index: BatchItemExportStatus.saving,
      };
      emit(state.copyWith(itemStatuses: statuses, saveAllCurrent: step + 1));

      final BatchItemExportStatus outcome = await _performSave(item, result);
      if (isClosed) return;

      if (outcome == BatchItemExportStatus.saved) {
        saved++;
      } else if (outcome == BatchItemExportStatus.permissionDenied) {
        failed++;
        denied = true;
      } else if (outcome == BatchItemExportStatus.failed) {
        failed++;
      }

      statuses = <int, BatchItemExportStatus>{...statuses, index: outcome};
      emit(
        state.copyWith(
          itemStatuses: statuses,
          savedCount: saved,
          failedCount: failed,
          permissionDenied: denied,
        ),
      );
    }

    if (isClosed) return;
    emit(
      state.copyWith(
        isSavingAll: false,
        savedCount: saved,
        failedCount: failed,
        skippedCount: skipped,
        permissionDenied: denied,
        hasCompletedSaveAll: true,
      ),
    );
  }

  Future<void> saveItem(int index, BatchItem item) async {
    if (isClosed || state.isSavingAll) return;
    final CompressedImage? result = item.result;
    if (item.status != BatchItemStatus.done || result == null) return;
    if (state.statusFor(index) == BatchItemExportStatus.saving) return;

    emit(
      state.copyWith(
        itemStatuses: <int, BatchItemExportStatus>{
          ...state.itemStatuses,
          index: BatchItemExportStatus.saving,
        },
        permissionDenied: false,
        lastShareFailed: false,
      ),
    );

    final BatchItemExportStatus outcome = await _performSave(item, result);
    if (isClosed) return;

    emit(
      state.copyWith(
        itemStatuses: <int, BatchItemExportStatus>{
          ...state.itemStatuses,
          index: outcome,
        },
        permissionDenied: outcome == BatchItemExportStatus.permissionDenied,
      ),
    );
  }

  Future<void> shareItem(int index, BatchItem item) async {
    if (isClosed) return;
    final CompressedImage? result = item.result;
    if (item.status != BatchItemStatus.done || result == null) return;

    emit(state.copyWith(lastShareFailed: false));
    try {
      await _exporter.share(
        bytes: result.bytes,
        fileName: item.outputFileName,
        mimeType: result.format.mimeType,
      );
    } on Object {
      if (isClosed) return;
      emit(state.copyWith(lastShareFailed: true));
    }
  }

  Future<BatchItemExportStatus> _performSave(
    BatchItem item,
    CompressedImage result,
  ) async {
    try {
      final SaveOutcome outcome = await _exporter.save(
        bytes: result.bytes,
        fileName: item.outputFileName,
        mimeType: result.format.mimeType,
      );
      return switch (outcome) {
        SaveOutcome.saved => BatchItemExportStatus.saved,
        SaveOutcome.cancelled => BatchItemExportStatus.cancelled,
        SaveOutcome.permissionDenied => BatchItemExportStatus.permissionDenied,
        SaveOutcome.failed => BatchItemExportStatus.failed,
      };
    } on Object {
      return BatchItemExportStatus.failed;
    }
  }
}
