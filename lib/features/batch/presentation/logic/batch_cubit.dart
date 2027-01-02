import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../image_compress/domain/entities/compression_failure.dart';
import '../../../image_compress/domain/entities/compression_source.dart';
import '../../../image_compress/domain/entities/image_compression_settings.dart';
import '../../../image_compress/domain/services/image_compressor.dart';
import '../../domain/entities/batch_item.dart';
import 'batch_state.dart';

/// Runs a queue of files, one at a time, and never lets one failure stop the
/// rest.
class BatchCubit extends Cubit<BatchState> {
  BatchCubit(this._compressor) : super(const BatchIdle());

  final ImageCompressor _compressor;
  bool _cancelled = false;

  /// Queues [sources] with one set of settings and starts working through
  /// them. Calling it again while a batch runs is ignored.
  Future<void> start({
    required List<CompressionSource> sources,
    required ImageCompressionSettings settings,
    bool continueOnError = true,
  }) async {
    if (isClosed || state is BatchRunning || sources.isEmpty) return;
    _cancelled = false;

    List<BatchItem> items = <BatchItem>[
      for (final CompressionSource source in sources)
        BatchItem(source: source, settings: settings),
    ];
    emit(BatchRunning(items: items, currentIndex: 0));

    for (int index = 0; index < items.length; index++) {
      if (isClosed) return;
      if (_cancelled) {
        items = _markRemainingCancelled(items, index);
        emit(BatchCancelled(items: items));
        return;
      }
      items = _replace(
        items,
        index,
        items[index].copyWith(status: BatchItemStatus.running),
      );
      emit(
        BatchRunning(
          items: items,
          currentIndex: index,
          isCancelling: _cancelled,
        ),
      );

      try {
        final result = await _compressor.compress(
          source: items[index].source,
          settings: items[index].settings,
        );
        if (isClosed) return;
        items = _replace(
          items,
          index,
          items[index].copyWith(status: BatchItemStatus.done, result: result),
        );
      } on CompressionFailure catch (failure) {
        if (isClosed) return;
        items = _replace(
          items,
          index,
          items[index].copyWith(
            status: BatchItemStatus.failed,
            failureCode: failure.code,
          ),
        );
        if (!continueOnError) {
          break;
        }
      }

      if (_cancelled && index + 1 < items.length) {
        items = _markRemainingCancelled(items, index + 1);
        emit(BatchCancelled(items: items));
        return;
      }
    }

    if (isClosed) return;
    emit(BatchFinished(items: items));
  }

  /// Stops after the file in flight; what is already done stays done.
  void cancel() {
    if (isClosed || _cancelled) return;
    final BatchState current = state;
    if (current is! BatchRunning) return;
    _cancelled = true;
    emit(
      BatchRunning(
        items: current.items,
        currentIndex: current.currentIndex,
        isCancelling: true,
      ),
    );
  }

  void reset() {
    if (isClosed) return;
    _cancelled = false;
    emit(const BatchIdle());
  }

  List<BatchItem> _markRemainingCancelled(List<BatchItem> items, int start) {
    final List<BatchItem> copy = <BatchItem>[...items];
    for (int i = start; i < copy.length; i++) {
      if (copy[i].status == BatchItemStatus.waiting) {
        copy[i] = copy[i].copyWith(status: BatchItemStatus.cancelled);
      }
    }
    return copy;
  }

  List<BatchItem> _replace(List<BatchItem> items, int index, BatchItem item) {
    final List<BatchItem> copy = <BatchItem>[...items];
    copy[index] = item;
    return copy;
  }
}
