import '../../domain/entities/batch_item.dart';
import '../../domain/entities/batch_summary.dart';

/// Where the batch is.
sealed class BatchState {
  const BatchState();
}

class BatchIdle extends BatchState {
  const BatchIdle();
}

/// Files are queued or running. [currentIndex] is the one being worked on.
class BatchRunning extends BatchState {
  const BatchRunning({
    required this.items,
    required this.currentIndex,
    this.isCancelling = false,
  });

  final List<BatchItem> items;
  final int currentIndex;
  final bool isCancelling;

  int get finished => items.where((BatchItem item) => item.isFinished).length;

  double get progress => items.isEmpty ? 0 : finished / items.length;
}

/// The queue is finished; nothing is left to run.
class BatchFinished extends BatchState {
  const BatchFinished({required this.items});

  final List<BatchItem> items;

  BatchSummary get summary => BatchSummary.of(items);
}

/// The user stopped the queue before every file ran. Completed items stay
/// available for inspection, saving, and sharing.
class BatchCancelled extends BatchState {
  const BatchCancelled({required this.items});

  final List<BatchItem> items;

  BatchSummary get summary => BatchSummary.of(items);
}
