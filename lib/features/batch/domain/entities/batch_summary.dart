import 'batch_item.dart';

/// What a finished or cancelled batch did, in numbers worth showing.
class BatchSummary {
  const BatchSummary({
    required this.total,
    required this.succeeded,
    required this.failed,
    required this.cancelled,
    required this.originalBytes,
    required this.resultBytes,
  });

  factory BatchSummary.of(List<BatchItem> items) {
    int succeeded = 0;
    int failed = 0;
    int cancelled = 0;
    int original = 0;
    int result = 0;
    for (final BatchItem item in items) {
      if (item.status == BatchItemStatus.done && item.result != null) {
        succeeded++;
        original += item.result!.originalByteSize;
        result += item.result!.byteSize;
      } else if (item.status == BatchItemStatus.failed) {
        failed++;
      } else if (item.status == BatchItemStatus.cancelled) {
        cancelled++;
      }
    }
    return BatchSummary(
      total: items.length,
      succeeded: succeeded,
      failed: failed,
      cancelled: cancelled,
      originalBytes: original,
      resultBytes: result,
    );
  }

  final int total;
  final int succeeded;
  final int failed;
  final int cancelled;
  final int originalBytes;
  final int resultBytes;

  int get savedBytes => originalBytes - resultBytes;

  double get savedFraction =>
      originalBytes == 0 ? 0 : savedBytes / originalBytes;
}
